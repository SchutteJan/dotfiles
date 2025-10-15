#!/bin/bash

set -xe

git rebase --show-current-patch > /dev/null

if [[ ! -f "bun.lock" ]]; then
    echo "no bun.lock in ."
    exit 1
fi

git checkout --theirs bun.lock

bun install

git add bun.lock

echo "should be good"
