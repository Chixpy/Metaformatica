# TravelLexOrd

Traveling Salesperson Problem brute-forced  with getting all path  permutations
with a Lexicografical Order algorithm.

## Information

_Traveling Salesperson Problem_ consists in  finding the sortest path to  visit
a number of cities (and sometimes come back to home included). An algorithm  to
get all permutations  of the path  can be  used to find  the best solution.  In
this program  _Narayana Pandita's Lexicografical  Order_ algorithm  is used  to
generate them.

It's a brute force  algorithm wich generates all  posible paths and the  number
of  possible  paths  is  `NCities!`  or  `Factorial(NCities)`.  The  number  of
iterations with  20  cities overflows  an 64bits  unsigned  integer. Doing  one
iteration per  frame (at 30  fps) with  only 6  cities takes 4  seconds and  10
cities are nearly 34 hours.

This algorithm ensures the best solution...  when finished and if the  universe
doesn't end before.

It can  be improved doing  as many  iterations per  frame but 10  or 11  cities
maybe is the limit that anyone can wait.

This program shows step by step how this algorithm works.

### Variants and improvements

- [x] Is obvious that one iteration per frame is impractical, so in this
  program we can switch between do one iteration per frame and do as many it
  can without disturbing frame rate.
- In this concrete case:
  - [x] Inversed paths are equivalent: `[1, 2, 4, 3]` and `[4, 3, 1, 2]` are
    the same when checking their lenght.
    - We can ignore them by testing if `OrderList[0] <
      OrderList[High(OrderList)]`. It's not relevant because the actual
      problem is the total number of iterations needed, not how long takes to
      compute each. But...
    - ... as a Lexicographical Order is used to generate permutations, we can
      stop after first half of permutations are tested, cutting time needed by
      half. Second half permutations are the inverses of the first half
      (althought not in any order). We can calculate `N! / 2` iterations and
      stop when reached. Not sure if a condition in the algorithm can do it by
      itself.
  - As our traveler come back home, order is cyclic, so paths: [1, 2, 4, 3];
    [2, 4, 3, 1]; [4, 3, 1, 2] and [3, 1, 2, 4] are equivalent. To prevent the
    generation of this kind of permutations we can keep one element in a fixed
    position and permutate the others, cutting the number of iterations by `N`
    (i.e. `O((N-1)!)`).
  - Doing both optimizations we can reduce the number of itrations from `N!`
    to `(N - 1)! / 2`. Allowing to add one more city (and a half) to get the
    solution in the same time.
- [x] Optimizing the algoritm to get the permutations and the computation of
  each one can help a little increasing the number of iterations that we can
  compute each frame. This kind of optimizations are not much significant.
    - In the algorithm it self: Inverse searching, `Inc`/`Dec`, etc...
      - There are more efficient algorithms to get the permutations (_Heap's
        Algorithm_ and others), but as they not assure a Lexicografical Order
        of the permutations, the "no generation of inverses" optimization
        can't be used (unless they have it own way to do it).
    - In the computation of the permutation: Use of square of distances
      instead actual ones wich requires an square root.
    - Optimizing the rest of the program will give more time to the algorithm
      to work. Decreasing FPS to 5 ([F10] until 200ms per frame), Turn off the
      FPS Info [F11], Turn off Help text [F1] (Turn on to show progress) and
      [F] to do as many iterations per frame it can.

### Version log

1. Initial program.

## Compiling

From main directory (where `build.sh` and `Build.bat` are):

### Unix-like:

```
./build.sh
```

### Windows:

Dbl-Click over `Build.bat` or in command line:

```
build
```

On Windows, Free Pascal Compiler program is suposed to be in `PATH`  enviroment
variable and  executable's folder  must have  _SDL3.dll_ (and  other _.dll_  if
needed) and be sure that they are for the compiled architecture (32/64bits).

If Lazarus is  used, maybe it's needed  to add manually  used units folders  to
the project.

### Scripts, Parameters and Executable

Both script files simply do the following:

1. Change to script directory.
2. Create FPC output directories (defined in `FPCArgs.fpc`):
  - `bin` for executable.
  - `../../../0Common/lib` for libraries (`.o`, `.ppu`).
3. Change to `{MainProg}.pas` directory.
4. Run `fpc @FPCArgs.fpc {MainProg}.pas [OtherParameters]`.
5. Return to initial directory.

So,

- FPC parameters can be passed to scripts to add or override `FPCArgs.fpc` ones.
- Parameter `-dRELEASE` generates a smart linked, stripped and optimized
  executable. By default, debug one will be created with debug info, error
  checking fallback and `heaptrc` unit for memory leaks.

Executable  program  will   be  created  in  `bin/`   directory.  As  said   in
_Compiling_,  it need  _at  least_ find  `SDL3.{dll|o}`.  In Windows  it's  not
common to have  it in  a system folder,  so it  needs a copy  of `SDL3.dll`  in
executable's folder.

Furthermore, executable  will change  its  current directory  to the  directory
where it resides to  search external files  if needed (own _SDL3Engine_  config
file for example).

## Usage

By default some keys are assigned:

- **[ESC]**: Exit the program.
- **[F1]**: Toggle help text inside of the program.
- **[F10..F12]**: Decrease / Toggle / Increase FPS.

In this program:

- **[C]**: Change position of the cities.
- **[UP]** / **[DOWN]**: Change number of cities.
- **[F]**: Toggle doing a step per frame or all steps it can in frame time.

## Sources and more information

- https://www.quora.com/How-would-you-explain-an-algorithm-that-generates-permutations-using-lexicographic-ordering
- **The Coding Train Challenge #035.3 - Traveling Salesperson (Lexicographic Order)**
  by Daniel Shiffman.
  - JavaScript code.
  - http://codingtra.in - http://patreon.com/codingtrain
  - Video of implementation: https://youtu.be/9Xy-LMAfglE
  - Port to Proccessing by [Max](https://github.com/TheLastDestroyer)
