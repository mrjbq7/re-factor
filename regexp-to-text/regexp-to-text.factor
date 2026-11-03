
USING: accessors arrays combinators kernel locals math math.parser regexp.ast
regexp.classes regexp.parser sequences strings vectors ;

IN: regexp-to-text

<PRIVATE

GENERIC: (regexp>text) ( ast-node -- string )

: literal>text ( string -- text )
    [
        {
            { CHAR: ' [ "\\'" ] }
            { CHAR: \\ [ "\\\\" ] }
            { CHAR: \n [ "\\n" ] }
            { CHAR: \r [ "\\r" ] }
            { CHAR: \t [ "\\t" ] }
            [ dup 32 < over 127 = or
              [ >hex "\\u{" "}" surround ] [ 1string ] if ]
        } case
    ] { } map-as concat "'" "'" surround ;

M: integer (regexp>text) 1string literal>text ;

M: range-class (regexp>text)
    [ from>> ] [ to>> ] bi
    [ (regexp>text) ] bi@ " to " glue ;

M: alternation (regexp>text)
    [ first>> ] [ second>> ] bi
    [ (regexp>text) ] bi@ " or " glue ;

! Flatten only concatenations: groups and repetitions remain separate terms.
: concatenation>terms ( node -- seq )
    dup concatenation? [
        [ first>> concatenation>terms ] [ second>> concatenation>terms ] bi append
    ] [ 1array ] if ;

:: merge-literal ( terms node -- )
    node integer? [
        terms empty? [ t ] [ terms last string? not ] if
        [ node 1string terms push ]
        [ terms last node suffix terms set-last ] if
    ] [ node terms push ] if ;

: merge-literals ( nodes -- terms )
    V{ } clone swap [ over swap merge-literal ] each ;

M: concatenation (regexp>text)
    concatenation>terms merge-literals [
        dup string? [ literal>text ] [
            dup alternation?
            [ (regexp>text) "(" ")" surround ] [ (regexp>text) ] if
        ] if
    ] map " then " join ;

! Parentheses keep the scope of repetition and assertions unambiguous.
: term>text ( node -- string )
    (regexp>text) "(" ")" surround ;

M: star (regexp>text)
    term>> term>text "zero or more " prepend ;

M: primitive-class (regexp>text)
    class>> (regexp>text) ;

M: digit-class (regexp>text)
    drop "digits" ;

M: t (regexp>text) drop "any character" ;
M: f (regexp>text) drop "no character" ;

M: not-class (regexp>text)
    class>> term>text "not " prepend ;

M: or-class (regexp>text)
    seq>> [ term>text ] map " or " join ;

M: and-class (regexp>text)
    seq>> [ term>text ] map " and " join ;

M: category-class (regexp>text)
    category>> "Unicode category " prepend ;

M: category-range-class (regexp>text)
    category>> 1string "Unicode category group " prepend ;

M: script-class (regexp>text)
    script>> "Unicode script " prepend ;

M: capture-group (regexp>text)
    [ term>> term>text ] [ name>> ] bi
    [ "capture named " swap append ": " append prepend ]
    [ "capture " prepend ] if* ;

M: negation (regexp>text)
    term>> term>text "complement of " prepend ;

M: lookahead (regexp>text)
    term>> term>text "look ahead for " prepend ;

M: lookbehind (regexp>text)
    term>> term>text "look behind for " prepend ;

M: tagged-epsilon (regexp>text)
    tag>> dup t = [ drop "empty string" ] [ (regexp>text) ] if ;

M: at-least (regexp>text)
    n>> number>string "at least " " times" surround ;

M: from-to (regexp>text)
    [ n>> ] [ m>> ] bi 2dup =
    [ drop number>string "exactly " " times" surround ]
    [ [ number>string ] bi@ " to " glue " times" append ] if ;

M: repeated (regexp>text)
    [ times>> (regexp>text) ] [ term>> term>text ] bi " " glue ;

M: options (regexp>text)
    [ on>> ] [ off>> ] bi
    [ [ (regexp>text) ] map ", " join ] bi@
    [ "enable [" "]" surround ] [ "disable [" "]" surround ] bi*
    "; " glue ;

M: with-options (regexp>text)
    [ options>> (regexp>text) ] [ tree>> term>text ] bi
    ": " glue ;

M: dot (regexp>text) drop "any character allowed by dot mode" ;

M: letter-class (regexp>text) drop "lowercase letters" ;

M: LETTER-class (regexp>text) drop "uppercase letters" ;

M: Letter-class (regexp>text) drop "letters" ;

M: alpha-class (regexp>text) drop "letters or digits" ;

M: non-newline-blank-class (regexp>text) drop "whitespace except newline" ;

M: ascii-class (regexp>text) drop "ASCII characters" ;

M: punctuation-class (regexp>text) drop "punctuation" ;

M: java-printable-class (regexp>text) drop "letters, digits, or punctuation" ;

M: blank-class (regexp>text) drop "whitespace" ;

M: control-character-class (regexp>text) drop "control characters" ;

M: hex-digit-class (regexp>text) drop "hexadecimal digits" ;

M: java-blank-class (regexp>text) drop "space, tab, newline, vertical tab, bell, or carriage return" ;

M: c-identifier-class (regexp>text) drop "letters, digits, or underscore" ;

M: unmatchable-class (regexp>text) drop "no character" ;

M: terminator-class (regexp>text) drop "line terminators" ;

M: word-boundary-class (regexp>text) drop "word boundary" ;

M: beginning-of-input (regexp>text) drop "beginning of input" ;

M: ^crlf (regexp>text) drop "beginning of input (or line in multiline mode)" ;

M: $crlf (regexp>text) drop "end of input or before a final line terminator (or line in multiline mode)" ;

M: end-of-input (regexp>text) drop "end of input" ;

M: end-of-file (regexp>text) drop "end of input or before a final line terminator" ;

M: ^unix (regexp>text) drop "beginning of input (or line in Unix multiline mode)" ;

M: $unix (regexp>text) drop "end of input or before a final newline (or line in Unix multiline mode)" ;

M: word-break (regexp>text) drop "word boundary" ;

M: unix-lines (regexp>text) drop "Unix line endings" ;

M: dotall (regexp>text) drop "dot matches line terminators" ;

M: multiline (regexp>text) drop "multiline anchors" ;

M: case-insensitive (regexp>text) drop "case-insensitive matching" ;

M: reversed-regexp (regexp>text) drop "reverse matching" ;

PRIVATE>

: regexp>text ( regexp -- str )
    parse-regexp (regexp>text) ;
