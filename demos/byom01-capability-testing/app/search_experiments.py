"""Shared Search construction for the notebook experiments."""

from dataclasses import asdict, dataclass
from datetime import datetime, timezone
import time
from typing import Any

from azure.core.credentials import AzureKeyCredential, TokenCredential
from azure.core.exceptions import HttpResponseError
from azure.search.documents import SearchClient
from azure.search.documents.indexes import SearchIndexClient, SearchIndexerClient
from azure.search.documents.indexes.models import (
    AzureOpenAIEmbeddingSkill,
    AzureOpenAIVectorizer,
    AzureOpenAIVectorizerParameters,
    HnswAlgorithmConfiguration,
    HnswParameters,
    IndexingParameters,
    IndexingParametersConfiguration,
    InputFieldMappingEntry,
    OutputFieldMappingEntry,
    SearchField,
    SearchIndex,
    SearchIndexer,
    SearchIndexerDataContainer,
    SearchIndexerDataSourceConnection,
    SearchIndexerIndexProjection,
    SearchIndexerIndexProjectionSelector,
    SearchIndexerIndexProjectionsParameters,
    SearchIndexerSkillset,
    SplitSkill,
    VectorSearch,
    VectorSearchProfile,
)
from azure.search.documents.models import VectorizableTextQuery

API_VERSION = "2025-09-01"
DIMENSIONS = 1536


@dataclass(frozen=True)
class Configuration:
    identifier: str
    resource_uri: str
    deployment_id: str
    model_name: str
    model_version: str
    route: str

    # Give each route's index, skillset and indexer the same descriptive name.
    @property
    def prefix(self) -> str:
        route_name = {
            "search-without-apim": "direct-foundry",
            "premium-classic": "c03",
            "premium-v2": "c04",
        }.get(self.identifier, self.identifier.lower())
        return f"byom01-embedding-{route_name}"


def utc_now() -> str:
    return datetime.now(timezone.utc).isoformat()


def failure(error: HttpResponseError | TimeoutError | ValueError) -> dict[str, Any]:
    return {
        "status": "failed",
        "type": type(error).__name__,
        "code": str(getattr(getattr(error, "error", None), "code", "")),
        "message": str(error),
    }


def new_result(config: Configuration) -> dict[str, Any]:
    return {
        "configuration": asdict(config),
        "configure": {"status": "not-run"},
        "indexing": {"status": "not-run"},
        "query": {"status": "not-run"},
        "routing": {"status": "not-applicable" if config.identifier == "search-without-apim" else "pending"},
    }


def index_definition(config: Configuration, *, embedding_api_key: str | None = None) -> SearchIndex:
    return SearchIndex(
        name=config.prefix,
        fields=[
            SearchField(name="chunk_id", type="Edm.String", key=True, searchable=True, analyzer_name="keyword"),
            SearchField(name="parent_id", type="Edm.String", filterable=True),
            SearchField(name="title", type="Edm.String", searchable=True),
            SearchField(name="source", type="Edm.String", filterable=True, facetable=True),
            SearchField(name="source_path", type="Edm.String", filterable=True),
            SearchField(name="chunk", type="Edm.String", searchable=True),
            SearchField(
                name="vector", type="Collection(Edm.Single)", searchable=True,
                hidden=False, stored=True, vector_search_dimensions=DIMENSIONS,
                vector_search_profile_name="embedding-profile",
            ),
        ],
        vector_search=VectorSearch(
            algorithms=[HnswAlgorithmConfiguration(name="cosine-hnsw", parameters=HnswParameters(metric="cosine"))],
            profiles=[VectorSearchProfile(
                name="embedding-profile", algorithm_configuration_name="cosine-hnsw",
                vectorizer_name="embedding-vectorizer",
            )],
            vectorizers=[AzureOpenAIVectorizer(
                vectorizer_name="embedding-vectorizer",
                parameters=AzureOpenAIVectorizerParameters(
                    resource_url=config.resource_uri, deployment_name=config.deployment_id,
                    model_name=config.model_name, api_key=embedding_api_key or None,
                ),
            )],
        ),
    )


def skillset_definition(config: Configuration, *, embedding_api_key: str | None = None) -> SearchIndexerSkillset:
    return SearchIndexerSkillset(
        name=config.prefix,
        skills=[
            SplitSkill(
                name="split", context="/document", text_split_mode="pages",
                maximum_page_length=2000, page_overlap_length=200,
                inputs=[InputFieldMappingEntry(name="text", source="/document/content")],
                outputs=[OutputFieldMappingEntry(name="textItems", target_name="chunks")],
            ),
            AzureOpenAIEmbeddingSkill(
                name="embed", context="/document/chunks/*",
                resource_url=config.resource_uri, deployment_name=config.deployment_id,
                model_name=config.model_name, dimensions=DIMENSIONS, api_key=embedding_api_key or None,
                inputs=[InputFieldMappingEntry(name="text", source="/document/chunks/*")],
                outputs=[OutputFieldMappingEntry(name="embedding", target_name="vector")],
            ),
        ],
        index_projection=SearchIndexerIndexProjection(
            selectors=[SearchIndexerIndexProjectionSelector(
                target_index_name=config.prefix, parent_key_field_name="parent_id",
                source_context="/document/chunks/*",
                mappings=[
                    InputFieldMappingEntry(name="chunk", source="/document/chunks/*"),
                    InputFieldMappingEntry(name="vector", source="/document/chunks/*/vector"),
                    InputFieldMappingEntry(name="title", source="/document/metadata_storage_name"),
                    InputFieldMappingEntry(name="source", source="/document/metadata_storage_name"),
                    InputFieldMappingEntry(name="source_path", source="/document/metadata_storage_path"),
                ],
            )],
            parameters=SearchIndexerIndexProjectionsParameters(projection_mode="skipIndexingParentDocuments"),
        ),
    )


def configure(
    endpoint: str, credential: TokenCredential | AzureKeyCredential, config: Configuration,
    storage_resource_id: str, container: str, result: dict[str, Any],
    *, index: SearchIndex | None = None, skillset: SearchIndexerSkillset | None = None,
    api_version: str = API_VERSION,
    storage_connection_string: str | None = None,
    embedding_api_key: str | None = None,
) -> None:
    result["configure"] = {"status": "running", "started": utc_now()}
    # Clear downstream evidence when reconfiguring; an old run cannot verify a new route.
    result["indexing"] = {"status": "not-run"}
    result["query"] = {"status": "not-run"}
    result["routing"] = {"status": "not-applicable" if config.identifier == "search-without-apim" else "pending"}
    try:
        with SearchIndexerClient(endpoint, credential, api_version=api_version) as indexers:
            indexers.create_or_update_data_source_connection(SearchIndexerDataSourceConnection(
                name="byom01-education-support", type="azureblob",
                connection_string=storage_connection_string or f"ResourceId={storage_resource_id};",
                container=SearchIndexerDataContainer(name=container),
            ))
            with SearchIndexClient(endpoint, credential, api_version=api_version) as indexes:
                indexes.create_or_update_index(
                    index if index is not None else index_definition(config, embedding_api_key=embedding_api_key)
                )
            indexers.create_or_update_skillset(
                skillset if skillset is not None else skillset_definition(config, embedding_api_key=embedding_api_key)
            )
            indexers.create_or_update_indexer(SearchIndexer(
                name=config.prefix, data_source_name="byom01-education-support",
                target_index_name=config.prefix, skillset_name=config.prefix,
                is_disabled=True,
                parameters=IndexingParameters(
                    max_failed_items=0, max_failed_items_per_batch=0,
                    configuration=IndexingParametersConfiguration(
                        data_to_extract="contentAndMetadata", parsing_mode="default",
                        indexed_file_name_extensions=".md",
                    ),
                ),
            ))
    except (HttpResponseError, ValueError) as error:
        result["configure"].update(failure(error))
    else:
        result["configure"]["status"] = "success"
    result["configure"]["ended"] = utc_now()


def run_indexer(
    endpoint: str, credential: TokenCredential | AzureKeyCredential, config: Configuration,
    result: dict[str, Any], timeout: int = 900,
) -> None:
    if result["configure"]["status"] != "success":
        result["indexing"] = {"status": "not-run", "reason": "Configuration did not succeed"}
        return
    result["query"] = {"status": "not-run"}
    result["routing"] = {"status": "not-applicable" if config.identifier == "search-without-apim" else "pending"}
    started = datetime.now(timezone.utc)
    stage: dict[str, Any] = {"status": "running", "started": started.isoformat()}
    result["indexing"] = stage
    try:
        with SearchIndexerClient(endpoint, credential, api_version=API_VERSION) as client:
            indexer = client.get_indexer(config.prefix)
            indexer.is_disabled = False
            client.create_or_update_indexer(indexer)
            client.reset_indexer(config.prefix)
            client.run_indexer(config.prefix)
            deadline = time.monotonic() + timeout
            while time.monotonic() < deadline:
                execution = client.get_indexer_status(config.prefix).last_result
                if execution and execution.start_time and execution.start_time >= started:
                    # Reset is an intermediate record, not the result of the run just started.
                    if execution.status not in ("inProgress", "reset"):
                        stage.update(
                            status="success" if execution.status == "success" and execution.failed_item_count == 0 else "failed",
                            execution_status=str(execution.status),
                            processed=execution.item_count, failed=execution.failed_item_count,
                            error_message=execution.error_message,
                            errors=[entry.as_dict() for entry in execution.errors or []],
                            warnings=[entry.as_dict() for entry in execution.warnings or []],
                        )
                        break
                time.sleep(5)
            else:
                raise TimeoutError(f"{config.identifier} indexer did not complete in {timeout}s")
    except (HttpResponseError, TimeoutError) as error:
        stage.update(failure(error))
    stage["ended"] = utc_now()


def baseline_content(
    endpoint: str, credential: TokenCredential | AzureKeyCredential, config: Configuration, expected_sources: set[str],
) -> dict[str, Any]:
    with SearchClient(endpoint, config.prefix, credential, api_version=API_VERSION) as client:
        chunks = list(client.search(search_text="*", select=["source", "vector"]))
    actual = {chunk["source"] for chunk in chunks}
    valid_vectors = bool(chunks) and all(
        len(chunk.get("vector") or []) == DIMENSIONS and any(chunk["vector"]) for chunk in chunks
    )
    return {
        "status": "success" if actual == expected_sources and valid_vectors else "failed",
        "sources": sorted(actual), "expected_sources": sorted(expected_sources),
        "chunks": len(chunks), "nonempty_vectors": valid_vectors,
    }


def query(
    endpoint: str, credential: TokenCredential | AzureKeyCredential, config: Configuration,
    queries: list[tuple[str, str]], result: dict[str, Any],
) -> None:
    if result["indexing"]["status"] != "success":
        result["query"] = {"status": "not-run", "reason": "Indexing did not succeed"}
        return
    stage: dict[str, Any] = {"status": "running", "started": utc_now(), "results": []}
    result["query"] = stage
    try:
        with SearchClient(endpoint, config.prefix, credential, api_version=API_VERSION) as client:
            for text, expected_source in queries:
                hits = list(client.search(
                    vector_queries=[VectorizableTextQuery(text=text, fields="vector", k_nearest_neighbors=3)],
                    select=["title", "source", "chunk"], top=3,
                ))
                stage["results"].append({
                    "text": text, "expected_source": expected_source,
                    "expected_source_found": any(hit["source"] == expected_source for hit in hits),
                    "hits": [{"title": hit["title"], "source": hit["source"],
                              "passage": hit["chunk"], "score": hit["@search.score"]} for hit in hits],
                })
        stage["status"] = "success"
        stage["relevance"] = "success" if all(item["expected_source_found"] for item in stage["results"]) else "failed"
    except HttpResponseError as error:
        stage.update(failure(error))
    stage["ended"] = utc_now()
