# PermNarayanaPandita

Console visualizer for the lexicographic permutation algorithm (Narayana
Pandita).

## Information

Given a list of characters, the program generates its permutations in
lexicographic order and shows each step: the current permutation, the pivot
`i` and the successor `j`, the swap with the suffix to reverse, and the
resulting permutation.

This is not a port of The Coding Train Challenge #035.2 (Traveling
Salesperson, Lexicographic Order). That program is really a permutation
visualizer, so this project implements the permutation objective directly.

Optional filters skip equivalent permutations:

- Cyclic: `abc = bca = cab`.
- Inverse: `abc = cba`.

## Compiling

From this directory:

```
./build.sh
```

On Windows:

```
Build.bat
```

Add `-dRELEASE` for an optimized and stripped executable. The executable is
created in `bin/` and must run from there.

## Usage

```
PermNarayanaPandita [options] <characters>
```

Run `PermNarayanaPandita --help` for the full option list.

In process mode the output ends with the last shown permutation followed by
`-> FINISHED`. With `-p/--permutations` only the permutation list is printed
(the last one is already included).
