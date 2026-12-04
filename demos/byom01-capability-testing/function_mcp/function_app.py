from pathlib import Path

import azure.functions as func

app = func.FunctionApp()


@app.mcp_tool_trigger(
    arg_name="context",
    tool_name="get_support_contacts",
    description=(
        "Return the synthetic education-support directory: transport, attendance "
        "and family-language contacts, opening hours and availability. "
        "All records are fictional demo data, not real services."
    ),
    tool_properties="[]",
)
def get_support_contacts(context: str) -> str:
    return Path(__file__).with_name("contacts.json").read_text(encoding="utf-8")
