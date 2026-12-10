#!/usr/bin/env ys-0

use ys::taptest: :all

test::

- name: format-roundtrip
  cmnd: bin/ysd -R -
  stdi: |
    {"type":"object","properties":{"i":{"type":"integer","format":"int32"},"j":{"type":"integer","format":"int64"},"f":{"type":"number","format":"float"},"d":{"type":"number","format":"double"},"e":{"type":"string","format":"email"},"a":{"type":"array","format":"outer","items":{"type":"integer","format":"int32"}},"u":{"type":["integer","null"],"format":"int32"},"q":{"type":"string","format":"a \"b\""},"z":{"format":""}}}
  want: |
    OK

- name: canonical-format-alias
  cmnd: bin/ysd -f jsc -
  stdi: |
    {"type":"object","additionalProperties":false,"properties":{"port":{"type":"integer","format":"int32","minimum":1,"maximum":65535,"default":8133}}}
  want: |
    # Converted from JSON Schema
    port?: +Int32 1..65535 =8133

- name: duplicate-format
  cmnd: sh -c 'bin/ysd -f ysd - 2>&1 | perl -ne "print if \$. == 1"'
  stdi: |
    x: +Int32 format:int64
  want: |
    ysd: duplicate yamlschema directive: .format in format clause

- name: format-syntax-roundtrip
  cmnd: bin/ysd -f ysd -R -
  stdi: |
    integer: +Int format:int32
    shorthand: +Int:int64
    float: +Float32
    double: +Float64
    array: +Int:int32[] format:outer
    nullable: +Int:int32~
    quoted: +Str format:"a \"b\""
    empty: +Str format:""
  want: |
    OK

done:
