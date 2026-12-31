#!/usr/bin/env bash
set -euo pipefail

# Renders Formula/bloodbank.rb from a GitHub Release's SHA256SUMS file.
# Usage: render-homebrew-formula.sh <tag> <checksums-file> <out-file> [repository]

if [[ $# -lt 3 || $# -gt 4 ]]; then
  printf 'Usage: %s <tag> <checksums-file> <out-file> [repository]\n' "$0" >&2
  exit 1
fi

tag="$1"
checksums_file="$2"
out_file="$3"
repository="${4:-2wheeh/bloodbank}"

version="${tag#v}"
if [[ ! "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]]; then
  printf 'Invalid stable release tag: %s\n' "$tag" >&2
  exit 1
fi

if [[ ! -f "$checksums_file" ]]; then
  printf 'Checksums file not found: %s\n' "$checksums_file" >&2
  exit 1
fi

sha_for() {
  local asset="$1"
  local sha
  sha="$(awk -v name="$asset" '{ file = $2; sub(/^\*/, "", file); if (file == name) { print $1; exit } }' "$checksums_file")"
  if [[ ! "$sha" =~ ^[0-9a-fA-F]{64}$ ]]; then
    printf 'Missing or invalid SHA-256 for %s in %s\n' "$asset" "$checksums_file" >&2
    exit 1
  fi
  printf '%s' "$sha"
}

darwin_arm64_asset="bloodbank-darwin-arm64.gz"
darwin_x64_asset="bloodbank-darwin-x64.gz"
linux_arm64_asset="bloodbank-linux-arm64-musl.gz"
linux_x64_asset="bloodbank-linux-x64-musl-baseline.gz"

darwin_arm64_sha="$(sha_for "$darwin_arm64_asset")"
darwin_x64_sha="$(sha_for "$darwin_x64_asset")"
linux_arm64_sha="$(sha_for "$linux_arm64_asset")"
linux_x64_sha="$(sha_for "$linux_x64_asset")"

base_url="https://github.com/${repository}/releases/download/${tag}"

mkdir -p "$(dirname "$out_file")"
cat > "$out_file" <<EOF
class Bloodbank < Formula
  desc "Blood-native terminal pruner for linked Git worktrees and build artifacts"
  homepage "https://github.com/${repository}"
  version "${version}"
  license "MIT"

  on_macos do
    depends_on macos: :sequoia

    on_arm do
      url "${base_url}/${darwin_arm64_asset}"
      sha256 "${darwin_arm64_sha}"
    end

    on_intel do
      url "${base_url}/${darwin_x64_asset}"
      sha256 "${darwin_x64_sha}"
    end
  end

  on_linux do
    on_arm do
      url "${base_url}/${linux_arm64_asset}"
      sha256 "${linux_arm64_sha}"
    end

    on_intel do
      url "${base_url}/${linux_x64_asset}"
      sha256 "${linux_x64_sha}"
    end
  end

  def install
    binary = Dir["bloodbank-*"].first
    raise "bloodbank binary not found in archive" if binary.nil?

    bin.install binary => "bloodbank"
    generate_completions_from_executable(bin/"bloodbank", "completions", shells: [:bash, :zsh, :fish])
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/bloodbank --version").strip
  end
end
EOF
