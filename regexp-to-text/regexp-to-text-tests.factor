USING: kernel regexp-to-text sequences tools.test ;
IN: regexp-to-text.tests

{ "'ab'" } [ "ab" regexp>text ] unit-test
{ "('a' or 'b') then 'c'" } [ "(?:a|b)c" regexp>text ] unit-test
{ "'a' or 'b'" } [ "a|b" regexp>text ] unit-test
{ "digits" } [ "\\d" regexp>text ] unit-test
{ "'a' to 'z'" } [ "[a-z]" regexp>text ] unit-test
{ "zero or more ('ab')" } [ "(?:ab)*" regexp>text ] unit-test
{ "at least 1 times ('a')" } [ "a+" regexp>text ] unit-test
{ "exactly 3 times ('a')" } [ "a{3}" regexp>text ] unit-test
{ "2 to 4 times ('a')" } [ "a{2,4}" regexp>text ] unit-test
{ "capture ('a')" } [ "(a)" regexp>text ] unit-test
{ "capture named item: ('a')" } [ "(?<item>a)" regexp>text ] unit-test
{ "enable [case-insensitive matching]; disable [multiline anchors]: ('a')" }
[ "(?i-m:a)" regexp>text ] unit-test
{ "look ahead for ('a')" } [ "(?=a)" regexp>text ] unit-test
{ "not (look behind for ('a'))" } [ "(?<!a)" regexp>text ] unit-test
{ "empty string" } [ "" regexp>text ] unit-test

! Exercise every parser feature family, including compound and simplified classes.
{ t } [
    {
        "." "^a$" "\\A\\bword\\B\\Z\\z" "a?" "a??" "a*?" "a+?"
        "a{0}" "a{,3}" "a{2,}" "(?:a|bc)+" "(?#comment)"
        "(?~a)" "(?=ab)" "(?!ab)" "(?<=ab)" "(?<!ab)"
        "[abc]" "[^abc]" "[a-z&&d-f]" "[a-z--d-f]"
        "[a-c||x-z]" "[a-f~~d-z]" "[a&&b]" "[a||^a]"
        "\\w\\W\\s\\S\\d\\D" "\\p{L}" "\\p{Lu}" "\\P{Nd}"
        "\\p{script=Greek}" "\\p{lower}" "\\p{upper}" "\\p{alpha}"
        "\\p{ascii}" "\\p{alnum}" "\\p{punct}" "\\p{graph}"
        "\\p{blank}" "\\p{cntrl}" "\\p{xdigit}" "\\p{space}"
        "\\n\\t\\r" "\\x41\\u0042\\0103" "\\Q.*\\E" "(?s-d:.)"
    } [ regexp>text empty? not ] all?
] unit-test

{ "'ab' then digits then 'cd'" } [ "ab\\dcd" regexp>text ] unit-test
{ "'abcdef'" } [ "ab(?:cd)ef" regexp>text ] unit-test
{ "'a' then capture ('b') then 'c'" } [ "a(b)c" regexp>text ] unit-test
{ "'a\\'b'" } [ "a'b" regexp>text ] unit-test
{ "'\\\\'" } [ "\\\\" regexp>text ] unit-test
{ "'\\n\\t\\r'" } [ "\\n\\t\\r" regexp>text ] unit-test
{ "'\\u{0}'" } [ "\\x00" regexp>text ] unit-test
