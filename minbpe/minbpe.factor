! Copyright (C) 2026 John Benediktsson.
! See https://factorcode.org/license.txt for BSD license.
USING: accessors arrays assocs byte-arrays grouping
io.encodings.string io.encodings.utf8 kernel locals math
math.order math.statistics sequences sorting vectors ;

IN: minbpe

! Replace non-overlapping occurrences, scanning from left to right.
:: merge ( ids pair idx -- ids' )
    V{ } clone :> result
    0 :> i!
    [ i ids length < ] [
        i 1 + ids length < [
            i ids nth pair first =
            i 1 + ids nth pair second = and
        ] [ f ] if [
            idx result push
            i 2 + i!
        ] [
            i ids nth result push
            i 1 + i!
        ] if
    ] while result ;

TUPLE: bpe merges vocab ;

ERROR: invalid-vocab-size size ;
ERROR: unknown-token id ;

! Ties go to the first pair in the input, making training reproducible.
:: most-frequent-pair ( ids -- pair/f )
    ids 2 clump [ >array ] map :> pairs
    pairs histogram :> counts
    f :> best!
    0 :> count!
    pairs [| pair |
        pair counts at :> n
        n count > [ pair best! n count! ] when
    ] each best ;

:: train-bpe ( text vocab-size -- bpe )
    vocab-size integer? [ vocab-size 256 >= ] [ f ] if
    [ ] [ vocab-size invalid-vocab-size ] if
    text utf8 io.encodings.string:encode >vector :> ids!
    H{ } clone :> merges
    256 <iota> [ dup 1array ] H{ } map>assoc :> vocab
    256 :> idx!
    [ idx vocab-size < ids length 1 > and ] [
        ids most-frequent-pair :> pair
        idx pair merges set-at
        pair first vocab at pair second vocab at append
        idx vocab set-at
        ids pair idx merge ids!
        idx 1 + idx!
    ] while
    merges vocab bpe boa ;

! A compact default model; short training texts stop when no pair remains.
: <bpe> ( text -- bpe ) 512 train-bpe ;

:: encode ( text bpe -- ids )
    text utf8 io.encodings.string:encode >vector :> ids!
    ! Token IDs are merge ranks. Apply each learned rule in rank order.
    bpe merges>> >alist [ second ] sort-by [| entry |
        ids entry first entry second merge ids!
    ] each ids ;

:: decode ( ids bpe -- text )
    ids [| id |
        id bpe vocab>> at [ ] [ id unknown-token ] if*
    ] map concat >byte-array utf8 io.encodings.string:decode ;
