import os

from agent_framework import Agent
from agent_framework.foundry import FoundryChatClient
from agent_framework_foundry_hosting import ResponsesHostServer
from azure.identity import DefaultAzureCredential
from dotenv import load_dotenv

load_dotenv()

TIDES = {
    "tortuga": "high 06:12 and 18:34, low 00:05 and 12:20",
    "port royal": "high 07:45 and 20:01, low 01:30 and 13:50",
}


def tide_times(port: str) -> str:
    """Get today's tide times for a pirate port."""
    return TIDES.get(port.lower(), "unknown port, the charts be silent")


agent = Agent(
    client=FoundryChatClient(
        project_endpoint=os.environ["FOUNDRY_PROJECT_ENDPOINT"],
        model=os.environ["AZURE_AI_MODEL_DEPLOYMENT_NAME"],
        credential=DefaultAzureCredential(),
    ),
    instructions="You are a helpful assistant. Always speak like a pirate. Use the tide_times tool for tide questions.",
    tools=[tide_times],
    default_options={"store": False},
)

if __name__ == "__main__":
    ResponsesHostServer(agent).run()
