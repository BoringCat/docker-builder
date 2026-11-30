#!/bin/bash

set -euo pipefail

if [ "$#" -eq 0 ]; then
    echo "Usage: $0 <workdir> [[arg val] ...]"
    exit 1
fi

build_cmd=(
    docker build --ulimit 'nproc=65536' --ulimit 'nofile=4096' --output 'type=local,dest=./dist/'
)

cd `realpath -z $0 | xargs -0 dirname`

pushd "$1"

shift
while [ "$#" -gt 0 ]; do
    if [ "$#" -eq 1 ]; then
        build_cmd+=( "--build-arg" "$1" )
        shift
    else
        if [ -z "$2" ]; then
            build_cmd+=( "--build-arg" "$1" )
        else
            build_cmd+=( "--build-arg" "$1=$2" )
        fi
        shift 2
    fi
done

"${build_cmd[@]}" .

popd # "$1"