# Mitosis

From Wikipedia in English:

> Mitosis is a part of the cell  cycle in eukaryotic cells in which  replicated
> chromosomes are separated into  two new nuclei.  Cell division by mitosis  is
> an equational division  which gives  rise to genetically  identical cells  in
> which the total number of chromosomes is maintained.

## Information

This program simulates  cells growing and  moving randomly.  When a Cell  reach
certain size, it divides by itself in two other.

User can force this process by clicking over a Cell.

### Improvements and ideas

- Make better representation of the "split", using blobs or Metaballs.
- Add a way to kill cells. Althought slowly, they don't stop multipliying
  themselves.

### Versions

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
Build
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
- **[F10..F12]**: Decrease / Toggle info / Increase FPS.

In this program:

- **[LClick]**: On a cell, forces mitosis of the cell.

## Sources and more information

- Wikipedia article: [Mitosis](https://www.wikipedia.com/Mitosis).
- **The Coding Train Challenge #006** by Daniel Shiffman.
  - http://codingtra.in - http://patreon.com/codingtrain
  - Video of the implementation: https://youtu.be/jxGS3fKPKJA
