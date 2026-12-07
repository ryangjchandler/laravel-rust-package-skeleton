#!/usr/bin/env bash
#
# Fills in this skeleton's placeholders with your package's details.
# Run it once from the repository root: ./configure.sh

set -euo pipefail

cd "$(dirname "$0")"

if ! command -v perl >/dev/null 2>&1; then
    echo "configure.sh needs perl to rewrite files." >&2
    exit 1
fi

# ask VAR "Question" "default" "regex" "hint"
ask() {
    local var=$1 question=$2 default=$3 pattern=$4 hint=$5 answer
    while true; do
        if [[ -n $default ]]; then
            read -r -p "$question [$default]: " answer || true
        else
            read -r -p "$question: " answer || true
        fi
        answer=${answer:-$default}
        if [[ $answer =~ $pattern ]]; then
            printf -v "$var" '%s' "$answer"
            return
        fi
        echo "  $hint" >&2
    done
}

lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }
upper() { printf '%s' "$1" | tr '[:lower:]' '[:upper:]'; }

# "laravel-invoice-pdf" -> "InvoicePdf"
studly() {
    printf '%s' "$1" | perl -pe 's/^laravel[-_]//; s/[-_]rs$//; s/(?:^|[-_])([a-z0-9])/\U$1/g'
}

# "InvoicePdf" -> "invoice-pdf"
kebab() {
    printf '%s' "$1" | perl -pe 's/(?<=[a-z0-9])([A-Z])/-$1/g; $_ = lc'
}

git_name=$(git config user.name 2>/dev/null || true)
git_email=$(git config user.email 2>/dev/null || true)
folder=$(lower "$(basename "$PWD")" | tr -c 'a-z0-9_-' '-' | sed 's/-*$//')
[[ $folder =~ ^[a-z][a-z0-9_-]*$ ]] || folder=""

no_quotes='^[^"\\]+$'
no_quotes_hint='Required, and must not contain double quotes or backslashes.'

ask author_name "Author name" "$git_name" "$no_quotes" "$no_quotes_hint"
ask author_email "Author email" "$git_email" '^[^"\\ <>]+@[^"\\ <>]+$' "Enter a valid email address."
ask vendor_slug "GitHub username or organisation" "" '^[A-Za-z0-9][A-Za-z0-9-]*$' "Letters, numbers, and dashes only."
ask crate_name "Crate name" "$folder" '^[a-z][a-z0-9_-]*$' "Lowercase letters, numbers, dashes, and underscores, starting with a letter."
ask package_description "Package description" "" "$no_quotes" "$no_quotes_hint"
ask studly_name "Type prefix (gives ${crate_name}'s XServiceProvider and XConfig)" "$(studly "$crate_name")" '^[A-Z][A-Za-z0-9]*$' "PascalCase, such as Invoices."
env_default=$(upper "$(kebab "$studly_name" | tr '-' '_')")
ask env_prefix "Environment variable prefix" "$env_default" '^[A-Z][A-Z0-9_]*$' "Uppercase letters, numbers, and underscores, such as INVOICES."

crate_ident=$(printf '%s' "$crate_name" | tr '-' '_')
slug=$(kebab "$studly_name")

cat <<EOF

  Crate:            $crate_name (use $crate_ident::...)
  Service provider: ${studly_name}ServiceProvider
  Config section:   ${studly_name}Config
  Env variables:    ${env_prefix}_*
  Example route:    GET /$slug
  Author:           $author_name <$author_email>
  Repository:       https://github.com/$vendor_slug/$crate_name
  Description:      $package_description

EOF

read -r -p "Apply these values? [Y/n]: " confirm || true
if [[ $(lower "${confirm:-y}") != y* ]]; then
    echo "Nothing changed."
    exit 1
fi

export CRATE_NAME=$crate_name CRATE_IDENT=$crate_ident STUDLY_NAME=$studly_name \
    ENV_PREFIX=$env_prefix SLUG=$slug AUTHOR_NAME=$author_name AUTHOR_EMAIL=$author_email \
    VENDOR_SLUG=$vendor_slug PACKAGE_DESCRIPTION=$package_description YEAR=$(date +%Y)

# One pass per file, longest placeholders first, so a replaced value is never
# replaced again (for example a crate name that itself contains "skeleton").
find . -type f \
    -not -path './.git/*' -not -path './target/*' -not -name 'configure.sh' -not -name 'Cargo.lock' \
    -print0 | xargs -0 perl -0pi -e '
        BEGIN {
            %map = (
                "laravel-skeleton"     => $ENV{CRATE_NAME},
                "laravel_skeleton"     => $ENV{CRATE_IDENT},
                "Skeleton"             => $ENV{STUDLY_NAME},
                "SKELETON"             => $ENV{ENV_PREFIX},
                "skeleton"             => $ENV{SLUG},
                ":author_name"         => $ENV{AUTHOR_NAME},
                ":author_email"        => $ENV{AUTHOR_EMAIL},
                ":vendor_slug"         => $ENV{VENDOR_SLUG},
                ":package_description" => $ENV{PACKAGE_DESCRIPTION},
                ":year"                => $ENV{YEAR},
            );
        }
        s/<!--delete-->.*?<!--\/delete-->\n//s;
        s/(laravel-skeleton|laravel_skeleton|Skeleton|SKELETON|skeleton|:author_name|:author_email|:vendor_slug|:package_description|:year)/$map{$1}/g;
    '

rm -f Cargo.lock configure.sh

# Longer names can push lines past rustfmt's width.
if command -v cargo >/dev/null 2>&1; then
    cargo fmt >/dev/null 2>&1 || true
fi

echo
echo "Done. Run \`cargo test\` to build and test $crate_name."
