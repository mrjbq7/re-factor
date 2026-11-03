# MiniBPE

A basic byte-level byte pair tokenizer. Training starts with all 256 UTF-8
bytes and repeatedly merges the most frequent adjacent pair. Counts include
overlapping pairs; replacement proceeds left to right without overlap. Ties
are resolved by first occurrence in the current training sequence.

```factor
USING: minbpe ;

"abab" 258 train-bpe
"abab" swap encode  ! V{ 257 }

"héllo 世界" dup <bpe> [ encode ] keep decode
! "héllo 世界"
```

`train-bpe ( text vocab-size -- bpe )` accepts an integer vocabulary size of
at least 256. Training stops early when fewer than two tokens remain.
`<bpe> ( text -- bpe )` uses a maximum vocabulary size of 512.
`encode ( text bpe -- ids )` applies learned merges in token rank order;
`decode ( ids bpe -- text )` joins token bytes and decodes UTF-8.
Token IDs use ordinary integers, including IDs above 255. Every model can
encode unseen text because its vocabulary includes every byte.

This implements basic BPE without regex splitting, special tokens, or model
serialization.

Run tests from the Factor directory (adjust the vocabulary root as needed):

```sh
./factor -no-user-init -e='USING: vocabs.loader tools.test ; "/Users/john/Developer/re-factor" add-vocab-root "minbpe" require "minbpe" test :test-failures'
```
