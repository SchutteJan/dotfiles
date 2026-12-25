# Secrets managed through gnome-keyring
# Add one:   secret-tool store --label=NAME service fish-env name NAME
# Load them: load_api_keys  (exports into the current shell only)

function load_api_keys --description "Export API keys from gnome-keyring"
    for name in OPENAI_API_KEY ANTHROPIC_API_KEY GOOGLE_API_KEY CEREBRAS_API_KEY
        if set -l value (secret-tool lookup service fish-env name $name)
            set -gx $name $value
        else
            echo "load_api_keys: $name not found in keyring" >&2
        end
    end
end
