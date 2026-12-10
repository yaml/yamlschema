#!/usr/bin/env ys-0

use ys::taptest: :all

test::

- name: compact-enums-use-comma-space
  cmnd: bin/ysd -t ysd -
  stdi: |
    {
      "properties": {
        "mode": {
          "type": "string",
          "enum": ["debug", "info", "warning", "error", "fatal"],
          "default": "info"
        }
      }
    }
  want: |
    # Converted from JSON Schema
    .open: true

    mode?: +Str [debug, =info, warning, error, fatal]

- name: overlong-enum-and-description-use-separate-clauses
  cmnd: bin/ysd -t ysd -
  stdi: |
    {
      "properties": {
        "mode": {
          "type": "string",
          "enum": [
            "debug mode", "info mode", "warning mode",
            "error mode", "fatal mode"
          ],
          "default": "info mode",
          "description": "Component logging mode."
        }
      }
    }
  want: |
    # Converted from JSON Schema
    .open: true

    mode?: +Str
      [debug mode, =info mode, warning mode, error mode, fatal mode]
      -"Component logging mode."

- name: long-enum-wraps-only-after-commas
  cmnd: bin/ysd -t ysd -
  stdi: |
    {
      "properties": {
        "mode": {
          "type": "string",
          "enum": [
            "debug", "info", "warning", "error", "fatal",
            "extremely-long-alpha-setting",
            "extremely-long-beta-setting"
          ],
          "description": "Select the logging behavior used by every component in this deployment."
        }
      }
    }
  want: |
    # Converted from JSON Schema
    .open: true

    mode?: +Str
      [debug, info, warning, error, fatal, extremely-long-alpha-setting,
      extremely-long-beta-setting]
      -"Select the logging behavior used by every component in this deployment."

- name: nested-description-wraps-at-physical-column-80
  cmnd: bin/ysd -t ysd -
  stdi: |
    {
      "properties": {
        "harborComponent": {
          "type": "object",
          "properties": {
            "config": {
              "type": "object",
              "additionalProperties": {},
              "description": "Primary component config. For env-driven components (core, exporter, trivy) it is flattened to env vars via toEnvVars. For file-driven components (registry, jobservice) it is the config file body passed through verbatim."
            }
          }
        }
      }
    }
  want: |
    # Converted from JSON Schema
    .open: true

    harborComponent?:
      config?: +Map{}
        -"Primary component config. For env-driven components (core, exporter,
        trivy) it is flattened to env vars via toEnvVars. For file-driven components
        (registry, jobservice) it is the config file body passed through verbatim."

- name: long-desc-pair-wraps-at-whitespace
  cmnd: bin/ysd -t ysd -
  stdi: |
    {
      "properties": {
        "storageCredentials": {
          "type": "object",
          "description": "BYO Secret references for storage credentials. The chart injects REGISTRY_STORAGE_<BACKEND>_<KEY> env vars on both the registry and registryctl containers (distribution honors these env overrides).",
          "properties": {
            "s3": {"type": "object"}
          }
        }
      }
    }
  want: |
    # Converted from JSON Schema
    .open: true

    storageCredentials?:
      -: BYO Secret references for storage credentials. The chart injects
        REGISTRY_STORAGE_<BACKEND>_<KEY> env vars on both the registry and
        registryctl containers (distribution honors these env overrides).
      s3?: +Map{}

- name: long-list-item-description-wraps
  cmnd: bin/ysd -t ysd -
  stdi: |
    {
      "type": "object",
      "properties": {
        "values": {
          "type": "array",
          "items": {
            "oneOf": [
              {"type": "string"},
              {
                "type": "object",
                "description": "A structured value with enough descriptive text to wrap cleanly onto a continuation line",
                "properties": {"name": {"type": "string"}}
              }
            ]
          }
        }
      }
    }
  want: |
    # Converted from JSON Schema
    .open: true

    values?:
      .one[]:
      - +Str
      - -: A structured value with enough descriptive text to wrap cleanly onto a
          continuation line
        name?: +Str

- name: wrapped-desc-pairs-retain-quoted-and-spaced-values
  cmnd: |
    sh -c '
      set -eu
      tmp=$(mktemp -d)
      trap "rm -r \"$tmp\"" EXIT
      cat > "$tmp/in.schema.json"
      bin/ysd -t ysd "$tmp/in.schema.json" > "$tmp/out.ysd.yaml"
      cat "$tmp/out.ysd.yaml"
      bin/ysd -f ysd -t jsc -C "$tmp/out.ysd.yaml" |
        ys -e "say: clojure::core/slurp(IN):json/load.properties.x.description"
    '
  stdi: |
    {
      "properties": {
        "x": {
          "type": "object",
          "description": "BYO Secret references:  the chart injects many registry storage credential environment variables on both the registry and registryctl containers without changing their values.",
          "properties": {"y": {"type": "string"}}
        }
      }
    }
  want: |
    # Converted from JSON Schema
    .open: true

    x?:
      -: 'BYO Secret references:  the chart injects many registry storage credential
        environment variables on both the registry and registryctl containers
        without changing their values.'
      y?: +Str
    BYO Secret references:  the chart injects many registry storage credential environment variables on both the registry and registryctl containers without changing their values.

- name: desc-pair-wrap-boundary-is-over-80
  cmnd: |
    sh -c '
      for width in 14 15; do
        first=$(printf "%060d" 0 | tr 0 a)
        last=$(printf "%0${width}d" 0 | tr 0 b)
        printf "%s%s\n" \
          "{\"properties\":{\"x\":{\"title\":\"X\"," \
          "\"description\":\"$first $last\"}}}" |
          bin/ysd -t ysd - |
          perl -ne \
            "chomp; print qq($width ), length, qq(\\n) if /^  -:|^    b/"
      done
    '
  want: |
    14 80
    15 65
    15 19

- name: line-wrap-boundary-is-over-80
  cmnd: |
    sh -c '
      for width in 69 70; do
        description=$(printf "%0${width}d" 0 | tr 0 a)
        printf \
          "{\"properties\":{\"x\":{\"type\":\"string\",\"description\":\"%s\"}}}\n" \
          "$description" |
          bin/ysd -t ysd - |
          perl -ne "chomp; print qq($width ), length, qq(\\n)"
      done
    '
  want: |
    69 28
    69 11
    69 0
    69 8
    69 74
    70 28
    70 11
    70 0
    70 8
    70 75

- name: wrapped-description-preserves-escapes-and-spacing
  cmnd: |
    sh -c '
      set -eu
      tmp=$(mktemp -d)
      trap "rm -r \"$tmp\"" EXIT
      cat > "$tmp/in.schema.json"
      bin/ysd -t ysd "$tmp/in.schema.json" > "$tmp/out.ysd.yaml"
      cat "$tmp/out.ysd.yaml"
      bin/ysd -f ysd -t jsc -C "$tmp/out.ysd.yaml" |
        ys -e "say: clojure::core/slurp(IN):json/load.properties.escaped.description"
    '
  stdi: |
    {
      "properties": {
        "escaped": {
          "type": "string",
          "description": "this: that # the other foo\\ bar and  two spaces plus enough ordinary words to force wrapping safely"
        }
      }
    }
  want: |
    # Converted from JSON Schema
    .open: true

    escaped?: +Str
      -"this:\ that \# the other foo\\ bar and  two spaces plus enough ordinary
      words to force wrapping safely"
    this: that # the other foo\ bar and  two spaces plus enough ordinary words to force wrapping safely

- name: indivisible-enum-member-may-exceed-80
  cmnd: |
    sh -c '
      member=$(printf "%090d" 0 | tr 0 a)
      printf \
        "{\"properties\":{\"x\":{\"type\":\"string\",\"enum\":[\"%s\"]}}}\n" \
        "$member" |
        bin/ysd -t ysd - |
        perl -ne "chomp; print length, qq(\\n)"
    '
  want: |
    28
    11
    0
    8
    94

- name: wrapped-enum-and-description-retain-schema-semantics
  cmnd: |
    sh -c '
      set -eu
      tmp=$(mktemp -d)
      trap "rm -r \"$tmp\"" EXIT
      cat > "$tmp/in.schema.json"
      bin/ysd -t ysd "$tmp/in.schema.json" > "$tmp/out.ysd.yaml"
      bin/ysd -f ysd -t jsc -C "$tmp/out.ysd.yaml" \
        > "$tmp/out.schema.json"
      ys -pe \
        "ARGS.0:read:json/load.properties.mode == ARGS.1:read:json/load.properties.mode" \
        -- "$tmp/in.schema.json" "$tmp/out.schema.json"
    '
  stdi: |
    {
      "properties": {
        "mode": {
          "type": "string",
          "enum": [
            "debug mode", "info mode", "warning mode",
            "error mode", "fatal mode"
          ],
          "default": "info mode",
          "description": "Component logging mode."
        }
      }
    }
  want: |
    true

- name: explicit-newlines-disable-width-wrapping
  cmnd: bin/ysd -f jsc -
  stdi: |
    {"type":"object","additionalProperties":false,"properties":{"kind":{"type":"string","description":"Kind is a string value representing the REST resource this object represents.\nMore info: https://example.com/a/long/path/that/should/not/be/wrapped/by/the/formatter"}}}
  want: |
    # Converted from JSON Schema
    kind?: |
      +Str
      -"Kind is a string value representing the REST resource this object represents.
      More info: https://example.com/a/long/path/that/should/not/be/wrapped/by/the/formatter"

- name: comment-wraps-with-indented-continuation
  cmnd: bin/ysd -f jsc -
  stdi: |
    {"$comment":"Generated by k0s docs json-schema. Do not edit this generated file directly. Use k0s config validate for additional semantic validation.","type":"object","additionalProperties":false,"properties":{"x":{"type":"string"}}}
  want: |
    # Converted from JSON Schema
    .$comment: Generated by k0s docs json-schema. Do not edit this generated file
      directly. Use k0s config validate for additional semantic validation.
    x?: +Str

- name: literal-description-empty-lines-have-no-spaces
  cmnd: bin/ysd -f jsc -
  stdi: |
    {"type":"object","additionalProperties":false,"properties":{"x":{"type":"string","description":"First\n\nLast"}}}
  want: |
    # Converted from JSON Schema
    x?: |
      +Str
      -"First

      Last"

- name: literal-enum-width-80
  cmnd: bin/ysd -f jsc -
  stdi: |
    {"type": "object", "additionalProperties": false, "properties": {"x": {"type": "string", "enum": ["aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"], "description": "First\nLast"}}}
  want: |
    # Converted from JSON Schema
    x?: |
      +Str [aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa]
      -"First
      Last"

- name: literal-enum-width-81
  cmnd: bin/ysd -f jsc -
  stdi: |
    {"type": "object", "additionalProperties": false, "properties": {"x": {"type": "string", "enum": ["aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"], "description": "First\nLast"}}}
  want: |
    # Converted from JSON Schema
    x?: |
      +Str
      [aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa]
      -"First
      Last"

done:
