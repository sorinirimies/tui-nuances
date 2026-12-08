#!/usr/bin/env nu
# ──────────────────────────────────────────────────────────────────────────────
# Mirror the default branch and the tags to Codeberg (mirror-codeberg.yml)
# ──────────────────────────────────────────────────────────────────────────────
#   nu scripts/ci/mirror_codeberg.nu
# Needs CODEBERG_TOKEN (write:repository), CODEBERG_USER, BRANCH and GITHUB_REPOSITORY.
# Without the token it only prints a notice. The mirror is read-only, so the push is
# forced (with a lease on nothing else): GitHub is the source of truth.
# ──────────────────────────────────────────────────────────────────────────────

export def basic_auth [user: string, token: string]: nothing -> string {
    $"($user):($token)" | encode base64
}

export def push_args [basic: string, repo: string, branch: string]: nothing -> list<string> {
    [-c $"http.extraheader=Authorization: Basic ($basic)" push --force
        $"https://codeberg.org/($repo).git"
        $"refs/remotes/origin/($branch):refs/heads/($branch)" --tags]
}

def main [] {
    let token = $env.CODEBERG_TOKEN? | default ""
    if ($token | is-empty) {
        print "::notice::CODEBERG_TOKEN is not set: nothing mirrored"
        return
    }
    let basic = basic_auth $env.CODEBERG_USER $token
    print $"::add-mask::($basic)"
    ^git ...(push_args $basic $env.GITHUB_REPOSITORY $env.BRANCH)
}
