#!/usr/bin/env bash
# <release> <dest_folder>
set -euo pipefail

build_folder=$2/build/$1
curr_dirname=$(dirname "$0")

mkdir -p $build_folder
mkdir -p $2/source

FORCE_REBUILD=${FORCE_REBUILD:-}

# @TODO We are explicitly checking the static lib
if [[ -f $build_folder/lib/libbrotlidec.a ]] && [[ -z $FORCE_REBUILD || $FORCE_REBUILD != "true" ]]; then
  echo "Skipping rebuild of brotli because lib file already exists"
  exit 0
fi

if [ ! -d $2/source/$1 ]; then
  $curr_dirname/download-and-unpack.sh https://github.com/google/brotli/archive/v$1.tar.gz $2

  mv $2/brotli-$1 $2/source/$1
  cd $2/source/$1
else
  cd $2/source/$1
  rm -rf $2/source/$1/out
fi

mkdir -p out && cd out

# CFLAGS=${CFLAGS:-}

# Release - Static

# We set those to -mmacosx-version-min=10.15 by default on macOS
# But cmake does not like it
if [ "$(uname)" == "Darwin" ]; then
  export CFLAGS=""
  export CCFLAGS=""
  export CXXFLAGS=""
  export LDFLAGS=""
fi

# brotli 1.2.1 dropped the configure-cmake wrapper; invoke cmake directly
cmake .. \
  -DCMAKE_BUILD_TYPE=Release \
  -DBUILD_SHARED_LIBS=OFF \
  -DBROTLI_DISABLE_TESTS=ON \
  -DBROTLI_BUILD_TOOLS=OFF \
  -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
  -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
  -DCMAKE_INSTALL_PREFIX:PATH=$build_folder \
  -DCMAKE_ARCHIVE_OUTPUT_DIRECTORY:PATH=$build_folder/lib \
  -DCMAKE_LIBRARY_OUTPUT_DIRECTORY:PATH=$build_folder/lib

cmake --build . --parallel

cp -r $2/source/$1/c/include $build_folder/include
