#!/usr/bin/env ys-0

use ys::taptest: :all

test::

- name: preserve-comment-union-bound-and-empty-object
  cmnd: bin/ysd -R test/files/preservation.schema.json
  want: |
    OK

- name: absent-array-minimum
  cmnd: bin/ysd -f ysd -C -
  stdi: |
    values:
      .list: +Str
      .size: [null, 255]
  want: |
    {"$schema":"https://json-schema.org/draft/2020-12/schema","type":"object","additionalProperties":false,"required":["values"],"properties":{"values":{"type":"array","maxItems":255,"items":{"type":"string"}}}}

- name: union-title-open-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": ["integer", "string"], "title": "Title"}}}
  want: |
    OK

- name: union-title-closed-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": ["integer", "string"], "title": "Title"}}, "additionalProperties": false}
  want: |
    OK

- name: nullable-union-multiline-open-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": ["string", "integer", "null"], "title": "Title", "description": "a\nb"}}}
  want: |
    OK

- name: nullable-union-multiline-closed-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": ["string", "integer", "null"], "title": "Title", "description": "a\nb"}}, "additionalProperties": false}
  want: |
    OK

- name: closed-object-title-open-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "object", "additionalProperties": false, "title": "Title"}}}
  want: |
    OK

- name: closed-object-title-closed-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "object", "additionalProperties": false, "title": "Title"}}, "additionalProperties": false}
  want: |
    OK

- name: closed-object-description-open-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "object", "additionalProperties": false, "description": "Description"}}}
  want: |
    OK

- name: closed-object-description-closed-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "object", "additionalProperties": false, "description": "Description"}}, "additionalProperties": false}
  want: |
    OK

- name: open-object-open-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "object", "description": "Open"}}}
  want: |
    OK

- name: open-object-closed-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "object", "description": "Open"}}, "additionalProperties": false}
  want: |
    OK

- name: annotation-only-open-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"description": "Annotation"}}}
  want: |
    OK

- name: annotation-only-closed-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"description": "Annotation"}}, "additionalProperties": false}
  want: |
    OK

- name: explicit-zero-minimum-open-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "array", "minItems": 0, "maxItems": 255, "items": {"type": "string"}}}}
  want: |
    OK

- name: explicit-zero-minimum-closed-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "array", "minItems": 0, "maxItems": 255, "items": {"type": "string"}}}, "additionalProperties": false}
  want: |
    OK

- name: positive-minimum-open-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "array", "minItems": 1, "maxItems": 255, "items": {"type": "string"}}}}
  want: |
    OK

- name: positive-minimum-closed-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "array", "minItems": 1, "maxItems": 255, "items": {"type": "string"}}}, "additionalProperties": false}
  want: |
    OK

- name: unbounded-array-open-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "array", "items": {"type": "string"}}}}
  want: |
    OK

- name: unbounded-array-closed-parent
  cmnd: bin/ysd -R -
  stdi: |
    {"type": "object", "properties": {"value": {"type": "array", "items": {"type": "string"}}}, "additionalProperties": false}
  want: |
    OK

- name: reject-null-upper-bound
  cmnd: sh -c 'bin/ysd -f ysd - >/dev/null 2>&1; test "$?" -ne 0'
  stdi: |
    value:
      .list: +Str
      .size: [0, null]
  want: ''

- name: reject-negative-upper-bound
  cmnd: sh -c 'bin/ysd -f ysd - >/dev/null 2>&1; test "$?" -ne 0'
  stdi: |
    value:
      .list: +Str
      .size: [null, -1]
  want: ''

- name: comments-roundtrip-without-warnings
  cmnd: sh -c 'bin/ysd -R - 2>&1'
  stdi: |
    {"$comment":"root comment","type":"object","properties":{"x":{"type":"string","$comment":"nested comment"}}}
  want: |
    OK

- name: absent-minimum-size-shorthand
  cmnd: bin/ysd -f ysd -t ysdc -J -C -
  stdi: |
    values:
      .list: +Str
      .size: ?-255
  want: |
    {"values":{".list":"+Str",".size":[null,255]}}

- name: emit-absent-minimum-size-shorthand
  cmnd: bin/ysd -f jsc -
  stdi: |
    {"type":"object","additionalProperties":false,"properties":{"values":{"type":"array","items":{"type":"string"},"maxItems":255}}}
  want: |
    # Converted from JSON Schema
    values?:
      .list: +Str
      .size: ?-255

- name: zero-maximum-size-shorthand
  cmnd: bin/ysd -f ysd -t ysdc -J -C -
  stdi: |
    values:
      .list: +Str
      .size: ?-0
  want: |
    {"values":{".list":"+Str",".size":[null,0]}}

- name: negative-maximum-size-shorthand-rejected
  cmnd: sh -c 'bin/ysd -f ysd - 2>&1 | perl -ne "print if \$. == 1"'
  stdi: |
    values:
      .list: +Str
      .size: ?--1
  want: |
    ysd: invalid yamlschema size: ?--1

done:
