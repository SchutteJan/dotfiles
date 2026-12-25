function p --description 'Run package manager commands (auto-detected)'
  set -l pm (bash /home/jan/dotfiles/detect-node-package-manager.sh)
  if test $status -eq 0
      command $pm $argv
  else
      echo "Failed to detect package manager" >&2
      return 1
  end
end
