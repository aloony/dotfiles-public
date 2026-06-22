#!/usr/bin/env python
"""
Remove all Docker images whose name (repository:tag) contains "claude".

If a container (running or stopped) is using one of those images and blocks
its deletion, the container is removed first, then the image deletion is
retried.

Usage:
    claude-wipe          # list matches, ask for confirmation, then wipe
    claude-wipe -y       # skip the confirmation prompt
    claude-wipe -n       # dry run: only show what would be removed
"""

import argparse
import subprocess as sp
import sys

MATCH = "claude"


def docker(*args: str) -> str:
    """Run a docker command, returning stripped stdout. Raises on failure."""
    return sp.run(
        ["docker", *args], check=True, capture_output=True, text=True
    ).stdout.strip()


def matching_images() -> list[tuple[str, str]]:
    """Return (image_id, reference) pairs whose name (repo:tag) contains MATCH."""
    out = docker(
        "images", "--no-trunc", "--format", "{{.ID}}\t{{.Repository}}\t{{.Tag}}"
    )
    images = []
    for line in filter(None, out.splitlines()):
        image_id, repo, tag = line.split("\t")
        ref = repo if tag == "<none>" else f"{repo}:{tag}"
        if MATCH in ref.lower():
            images.append((image_id, ref))
    return images


def containers_for(image_id: str) -> list[str]:
    """Container IDs (running or stopped) created from the given image."""
    out = docker("ps", "-a", "-q", "--filter", f"ancestor={image_id}")
    return out.splitlines() if out else []


def remove_image(image_id: str, ref: str) -> None:
    """Remove an image, force-removing any blocking containers first."""
    try:
        docker("rmi", image_id)
        print(f"  removed image {ref}")
        return
    except sp.CalledProcessError:
        pass  # most likely a container is still using it; deal with that below

    blockers = containers_for(image_id)
    if blockers:
        docker("rm", "-f", *blockers)
        print(f"  removed {len(blockers)} container(s) using {ref}")

    # Retry; -f also clears dangling parent refs left after the containers go.
    docker("rmi", "-f", image_id)
    print(f"  removed image {ref}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "-y", "--yes", action="store_true", help="skip the confirmation prompt"
    )
    parser.add_argument(
        "-n",
        "--dry-run",
        action="store_true",
        help="only show what would be removed",
    )
    opts = parser.parse_args()

    try:
        images = matching_images()
    except sp.CalledProcessError as exc:
        print(exc.stderr.strip() or "docker command failed", file=sys.stderr)
        return 1

    if not images:
        print(f'No images matching "{MATCH}".')
        return 0

    print(f'Images matching "{MATCH}":')
    for image_id, ref in images:
        blockers = containers_for(image_id)
        suffix = f"  ({len(blockers)} container(s) using it)" if blockers else ""
        print(f"  {ref}{suffix}")

    if opts.dry_run:
        return 0

    if not opts.yes:
        if input("Remove these images and their containers? [y/N] ").lower() != "y":
            print("Aborted.")
            return 1

    failed = False
    for image_id, ref in images:
        try:
            remove_image(image_id, ref)
        except sp.CalledProcessError as exc:
            print(f"  failed to remove {ref}: {exc.stderr.strip()}", file=sys.stderr)
            failed = True

    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
