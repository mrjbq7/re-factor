USING: accessors assocs kernel minbpe sequences tools.test ;
IN: minbpe

{ V{ } } [ { } { 1 2 } 256 merge ] unit-test
{ V{ 1 } } [ { 1 } { 1 2 } 256 merge ] unit-test
{ V{ 256 256 1 } } [ { 1 1 1 1 1 } { 1 1 } 256 merge ] unit-test
{ V{ 0 256 3 256 } } [ { 0 1 2 3 1 2 } { 1 2 } 256 merge ] unit-test
{ V{ 1 2 3 } } [ { 1 2 3 } { 2 1 } 256 merge ] unit-test

{ f } [ { } most-frequent-pair ] unit-test
{ f } [ { 1 } most-frequent-pair ] unit-test
{ { 1 2 } } [ { 1 2 1 2 3 } most-frequent-pair ] unit-test
{ { 2 1 } } [ { 2 1 2 } most-frequent-pair ] unit-test
{ { 1 1 } } [ { 1 1 1 2 3 } most-frequent-pair ] unit-test

{ 256 0 } [ "" <bpe> [ vocab>> assoc-size ] [ merges>> assoc-size ] bi ] unit-test
{ 256 0 } [ "x" <bpe> [ vocab>> assoc-size ] [ merges>> assoc-size ] bi ] unit-test
{ V{ 97 98 97 98 } } [ "abab" "abab" 256 train-bpe encode ] unit-test
{ V{ 256 256 } } [ "abab" "abab" 257 train-bpe encode ] unit-test
{ V{ 257 } } [ "abab" "abab" 258 train-bpe encode ] unit-test
{ { 97 98 } } [ "abab" <bpe> vocab>> 256 swap at ] unit-test
{ { 97 98 97 98 } } [ "abab" <bpe> vocab>> 257 swap at ] unit-test
{ 256 } [ "abc" 257 train-bpe merges>> { 97 98 } swap at ] unit-test
{ V{ 256 97 } } [ "aaa" "aaaa" 257 train-bpe encode ] unit-test

! An earlier merge wins over a later merge that overlaps it.
{ V{ 97 256 } } [ "abc" "bcbcabc" 258 train-bpe encode ] unit-test
{ V{ 120 121 122 } } [ "xyz" "abab" <bpe> encode ] unit-test
{ V{ } } [ "" "abab" <bpe> encode ] unit-test
{ "" } [ { } "abab" <bpe> decode ] unit-test

: round-trip ( text -- text' ) dup <bpe> [ encode ] keep decode ;
{ "hello, hello!" } [ "hello, hello!" round-trip ] unit-test
{ "héllo 世界 🌍" } [ "héllo 世界 🌍" round-trip ] unit-test
{ "\0\n\t" } [ "\0\n\t" round-trip ] unit-test
{ "unseen café 🦊" } [
    "unseen café 🦊" "abab" <bpe> [ encode ] keep decode
] unit-test

[ "abc" 255 train-bpe ] [ invalid-vocab-size? ] must-fail-with
[ "abc" 256.5 train-bpe ] [ invalid-vocab-size? ] must-fail-with
[ "abc" f train-bpe ] [ invalid-vocab-size? ] must-fail-with
[ { 999 } "abc" <bpe> decode ] [ unknown-token? ] must-fail-with
