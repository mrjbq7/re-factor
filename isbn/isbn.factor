
USING: ascii combinators kernel math math.parser sequences ;

IN: isbn

: digits ( str -- digits )
    [ dup digit? swap CHAR: X = or ] filter
    [ dup CHAR: X = [ drop 10 ] [ digit> ] if ] map ;

: isbn-10-check ( digits -- n )
    0 [ 10 swap - * + ] reduce-index 11 mod ;

: isbn-13-check ( digits -- n )
    0 [ even? 1 3 ? * + ] reduce-index 10 mod ;

: valid-isbn? ( str -- ? )
    digits dup length {
        { 10 [
            dup 9 head [ 10 < ] all?
            [ isbn-10-check 0 = ] [ drop f ] if
        ] }
        { 13 [
            dup [ 10 < ] all?
            [ isbn-13-check 0 = ] [ drop f ] if
        ] }
        [ 2drop f ]
    } case ;

: calc-isbn-10-check ( str -- check )
    digits isbn-10-check 11 swap - ;

: calc-isbn-13-check ( str -- check )
    digits isbn-13-check 10 swap - ;
