#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.11"
# dependencies = [
#     "openai"
# ]
# ///

import os
import sys
import subprocess
import argparse
from typing import List, Iterator, Literal

import openai  # Added to support OpenAPI provider

def get_current_directory_files() -> List[str]:
    """Get list of files in current directory, excluding hidden files"""
    return [f for f in os.listdir(".") if not f.startswith(".")]


def ensure_ollama_running() -> None:
    """Start ollama server if not already running"""
    try:
        subprocess.run(["pgrep", "ollama"], check=True, capture_output=True)
    except subprocess.CalledProcessError:
        print("Starting ollama server...")
        subprocess.Popen(["ollama", "serve"])
        # Wait a bit for server to start
        import time

        time.sleep(2)


def strip_markup_if_exists(response: str) -> str:
    """Strip bash markup if it exists"""
    if response.startswith("```bash") or response.startswith("```") or response.startswith("`"):
        return response.strip("```bash").strip("```").strip("`")
    return response


def get_shell_history(num_commands: int = 10) -> List[str]:
    """Get the last N commands from shell history by reading fish history file"""
    
    history_file = os.path.expanduser("~/.local/share/fish/fish_history")
    if not os.path.exists(history_file):
        print("Fish history file not found")
        return []

    try:
        # Read last N*4 lines since each command takes multiple lines in fish history
        with open(history_file, 'r') as f:
            lines = f.readlines()[-num_commands*4:]
        
        commands = []
        for line in lines:
            if line.strip().startswith("- cmd:"):
                cmd = line.strip()[7:].strip()  # Remove "- cmd: " prefix
                if cmd:
                    commands.append(cmd)
                if len(commands) >= num_commands:
                    break
                    
        return commands[-num_commands:]  # Return only the last N commands
        
    except Exception as e:
        print(f"Error reading fish history: {e}")
        return []


def build_prompt_context(description: str) -> str:
    """Build prompt context for the LLM using current directory files, shell history, and OS distribution."""
    files = get_current_directory_files()
    recent_commands = get_shell_history()
    distribution = (
        os.popen('cat /etc/os-release 2>/dev/null | grep "^NAME" | cut -d= -f2')
        .read()
        .strip()
        if sys.platform.startswith('linux') else 'N/A'
    )
    return f"""
Files in current directory: {", ".join(files)}
Files might not be related to the command you are trying to run.
Distribution: {distribution}
Recent commands:
{recent_commands}
From this context, provide a command line command that would: {description}
Return ONLY the command! Nothing else, no markup, no backticks""".strip()


def generate_command(description: str) -> str:
    """Get command based on description using ollama"""
    context = build_prompt_context(description)
    response = prompt_model([
                {
                    "role": "system",
                    "content": "You are an assistant providing only a command line command based on the provided context. Return ONLY the command, no explanation."
                },
                {"role": "user", "content": context}
            ])
    full_response = ""
    for chunk in response:
        piece = chunk.choices[0].delta.content or ""
        print(piece, end="", flush=True)
        full_response += piece
    print()
    return strip_markup_if_exists(full_response)

def prompt_model(messages: List, provider: Literal["ollama", "openai"] = "openai") -> Iterator[str]:
    if provider == "ollama":
        ensure_ollama_running()
        client = openai.OpenAI(
            base_url = 'http://localhost:11434/v1',
            api_key='ollama',
        )
        model = "phi4"
        # response = ollama.generate("phi4", prompt="".join(messages), stream=True, options={"temperature": 0.1})
    elif provider == "openai":
        client = openai.OpenAI()
        model = "gpt-4o-mini"
    
    response = client.chat.completions.create(
        model=model,
        messages=messages,
        temperature=0.1,
        stream=True
    )
    return response    

def main() -> None:
    parser = argparse.ArgumentParser(
        description="Infer commandline command from description"
    )
    parser.add_argument(
        "description", nargs="+", help="Description of what you want to do"
    )

    args = parser.parse_args()
    prompt = " ".join(args.description)
    
    command = generate_command(prompt)
        
    print("\nRun this command? (y/N) ", end="")
    confirmation = input().lower()
    if confirmation == "y":
        subprocess.run(command, shell=True)


if __name__ == "__main__":
    main()
