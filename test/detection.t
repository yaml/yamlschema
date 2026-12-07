#!/usr/bin/env ys-0

use ys::taptest: :all

test::

- name: stdin-json-schema-to-yamlschema
  cmnd: bin/ysd -
  stdi: |
    {"type":"object","properties":{"name":{"type":"string"}}}
  want: |
    # Converted from JSON Schema
    .open: true

    name?: +Str

- name: stdin-yaml-json-schema-to-yamlschema
  cmnd: bin/ysd -
  stdi: |
    type: object
    properties:
      name:
        type: string
  want: |
    # Converted from JSON Schema
    .open: true

    name?: +Str

- name: stdin-yamlschema-to-json-schema
  cmnd: bin/ysd -C -
  stdi: |
    name: +Str
  want: |
    {"$schema":"https://json-schema.org/draft/2020-12/schema","type":"object","additionalProperties":false,"required":["name"],"properties":{"name":{"type":"string"}}}

- name: stdin-converts-in-both-directions
  cmnd: bin/ysd - | bin/ysd -C -
  stdi: |
    {"type":"object","properties":{"name":{"type":"string"}}}
  want: |
    {"$schema":"https://json-schema.org/draft/2020-12/schema","type":"object","properties":{"name":{"type":"string"}}}

- name: generated-empty-yamlschema
  cmnd: bin/ysd -C -
  stdi: |
    # Converted from JSON Schema
    {}
  want: |
    {"$schema":"https://json-schema.org/draft/2020-12/schema","type":"object","additionalProperties":false}

- name: ambiguous-empty-map-defaults-to-json-schema
  cmnd: bin/ysd -
  stdi: '{}'
  want: |
    # Converted from JSON Schema
    {}

- name: explicit-format-overrides-detection
  cmnd: bin/ysd -f ysd -C -
  stdi: '{}'
  want: |
    {"$schema":"https://json-schema.org/draft/2020-12/schema","type":"object","additionalProperties":false}

done:
