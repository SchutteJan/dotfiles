#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.11"
# dependencies = [
#     "ollama",
# ]
# ///

import os
import sys
import subprocess
import argparse
from typing import List, Iterator

import ollama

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


def print_command(description: str) -> str:
    """Get command based on description using ollama"""
    files = get_current_directory_files()

    context = f"""
Files in current directory: {", ".join(files)}
Files might not be related to the command you are trying to run.
Distribution: {os.popen('cat /etc/os-release 2>/dev/null | grep "^NAME" | cut -d= -f2').read().strip() if sys.platform.startswith('linux') else 'N/A'}
From this context, provide a command line command that would: {description}
Return ONLY the command! Nothing else, no markup, no backticks"""
    ensure_ollama_running()
    response = ollama.generate("phi4", prompt=context, stream=True, options={"temperature": 0.1})
    full_response = ""
    for chunk in response:
        piece = chunk["response"]
        print(piece, end="", flush=True)
        full_response += piece
    print()
    return strip_markup_if_exists(full_response)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Infer commandline command from description"
    )
    parser.add_argument(
        "description", nargs="+", help="Description of what you want to do"
    )
    args = parser.parse_args()
    description = " ".join(args.description)
    command = print_command(description)
    print("\nRun this command? (y/N) ", end="")
    confirmation = input().lower()
    if confirmation == "y":
        subprocess.run(command, shell=True)


if __name__ == "__main__":
    main()
