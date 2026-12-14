# TravelRandom

Traveling Salesperson problem with random switch algorithm.

## Information

_Traveling Salesperson problem_ consists in  finding the sortest path to  visit
a number of cities  (and sometimes come back  to home included). Brute  forcing
the search will  increase exponentially iterations  and time  to find the  best
solution.

In this aproach,  the algorithm will switch  the order of  two cities in  every
iteration and test if new path is  sorter than previous one. To be clear,  next
iteration is done over new path, not over best known path.

It's an  algorithm  without ending  condition  not assuring  to  give the  best
solution to the problem at any time.

This program shows step by step how this algorithm works.

### Variants and improvements

- In actual programs using this algorithm must break the infinite loop
  defining the number of iterations or time expend in the loop.
  - [x] In this program we can switch between do one iteration per frame and
    do as many it can without disturbing frame rate.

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

- **The Coding Train Challenge #035.1 - Traveling Salesperson (Random Switch)**
  by Daniel Shiffman.
  - JavaScript code.
  - http://codingtra.in - http://patreon.com/codingtrain
  - Video of implementation: https://youtu.be/BAejnwN4Ccw
  - Port to Proccessing by [Max](https://github.com/TheLastDestroyer)
