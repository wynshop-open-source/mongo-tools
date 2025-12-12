#!/bin/bash
set -euo pipefail

version="${version:-${1:-}}"
if [[ -z "${version}" ]]; then
  echo "usage: $0 <version>" >&2
  echo "example: $0 100.13.0-wyn-1" >&2
  exit 2
fi

IMAGE_REPO="us-docker.pkg.dev/wyn-gar-oci/wynshop/mongo"
IMAGE_TAG="${IMAGE_REPO}:${version}"
COSIGN_KEY="gcpkms://projects/wyn-gar-oci/locations/global/keyRings/cosign/cryptoKeys/verification/cryptoKeyVersions/1"

docker build -f Dockerfile.gar -t "${IMAGE_TAG}" .

docker push "${IMAGE_TAG}"

DIGEST="$(
  docker inspect --format='{{range .RepoDigests}}{{println .}}{{end}}' "${IMAGE_TAG}" \
    | grep -m1 "^${IMAGE_REPO}@"
)"
if [[ -z "${DIGEST}" ]]; then
  echo "error: could not determine image digest for ${IMAGE_TAG}" >&2
  exit 1
fi
echo "$DIGEST"

cosign sign --key "${COSIGN_KEY}" "${DIGEST}" --tlog-upload=false