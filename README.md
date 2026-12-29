# Hemara

[![CI](https://github.com/port1991/hemara/actions/workflows/ci.yml/badge.svg)](https://github.com/port1991/hemara/actions/workflows/ci.yml)

A small scripting language with a REPL, written from scratch in the Blood programming language: lexer, parser, tree-walking interpreter and line editor, with no dependencies.

Hemara is an independent project by zatoshi.dev, built with the Blood programming language. It is not affiliated with or endorsed by the Blood project.

Hemara scripts use the `.hem` extension. The syntax is small and brace-based: `let` bindings, `fn` functions, `if`/`else`, `while` and `for ... in` loops, lists and maps.

## Features

- Values: numbers (64-bit floats), strings, booleans, `nil`, lists, maps and functions.
- Arithmetic `+ - * / %` (`+` also joins strings and lists, `"ab" * 3` repeats), comparisons, `and` / `or` / `not` with short-circuiting, `==` compares lists and maps by content.
- Variables with `let`, assignment and `+= -= *= /=`; assignment walks out to enclosing scopes, which is what makes closures work.
- `if` / `else if` / `else`, `while`, `for x in list`, `for c in string`, `for key in map`, `break` and `continue`.
- Functions: named (`fn f(a, b) { ... }`) or anonymous (`fn(a) { ... }`), first-class, with closures and recursion, `return`.
- Lists (`[1, 2, 3]`, indexing with negative indexes, `xs[i] = v`) and maps (`{name: "x", "k": 2}`, `m.key`, `m["key"]`). Lists and maps are references.
- Built-ins: `print`, `input`, `len`, `push`, `pop`, `insert`, `str`, `num`, `int`, `type`, `range`, `keys`, `values`, `has`, `contains`, `remove`, `join`, `split`, `chars`, `upper`, `lower`, `slice`, `reverse`, `sort`, `abs`, `floor`, `ceil`, `round`, `sqrt`, `pow`, `min`, `max`, `ord`, `chr`, `clock`, `assert`.
- The global list `args` holds the script path and the arguments after it.
- Errors show the file, line and column, the source line and a caret:

```console
$ hemara prices.hem
prices.hem:2:25: error: index 2 out of range for length 2
  |
2 | print(prices[0] + prices[2])
  |                         ^
```

- A REPL with line editing, history (Up/Down), Home/End, Ctrl-A/E/U/K/W and multi-line input for open brackets and blocks. When input is piped it runs without prompts and accepts `:help` and `:quit`.

## Install

Install Blood 0.0.26:

```sh
curl -fsSL https://blood-lang.org/install.sh | sh
```

Then build:

```sh
git clone https://github.com/port1991/hemara
cd hemara
blood pkg fetch
blood build hemara.main -o hemara
```

## Usage

```
usage:
  hemara FILE [args...]   run a script
  hemara -e CODE          run code from the command line
  hemara                  start the REPL (when stdin is a terminal)
  hemara --repl           start the REPL even when stdin is piped
  hemara --check FILE     parse only, report syntax errors
  hemara --version        print the version
  hemara --help           show this help
```

A program piped on standard input with no arguments is run as a script. Exit codes: 0 ok, 1 error in the script, 2 usage or I/O error.

## Examples

The scripts are in [`examples/`](examples/). All output below is real.

FizzBuzz ([`examples/fizzbuzz.hem`](examples/fizzbuzz.hem)):

```console
$ hemara examples/fizzbuzz.hem
1
2
Fizz
4
Buzz
Fizz
7
8
Fizz
Buzz
11
Fizz
13
14
FizzBuzz
16
17
Fizz
19
Buzz
```

Fibonacci, recursive and iterative ([`examples/fib.hem`](examples/fib.hem)):

```console
$ hemara examples/fib.hem
fib(0..14): 0 1 1 2 3 5 8 13 21 34 55 89 144 233 377
fib(25) = 75025
fib_iter(50) = 12586269025
```

Closures and higher-order functions ([`examples/closures.hem`](examples/closures.hem)):

```console
$ hemara examples/closures.hem
11 12 13
42
[1, 4, 9, 16]
```

A text task, counting words with a map ([`examples/wordfreq.hem`](examples/wordfreq.hem)):

```console
$ hemara examples/wordfreq.hem
words: 18 unique: 11
the: 4
quick: 3
dog: 2
fox: 2
and: 1
```

Arguments and input ([`examples/greet.hem`](examples/greet.hem)):

```console
$ printf 'Grace\n' | hemara examples/greet.hem Ada
Hello, Ada!
Your name: GRACE has 5 letters.
```

Conway's Game of Life on a small grid ([`examples/life.hem`](examples/life.hem)), first two generations:

```console
$ hemara examples/life.hem
generation 0
.#....................
..#...................
###...................
......................
......................
............###.......
......................
......................
......................
......................
generation 1
......................
#.#...................
.##...................
.#....................
.............#........
.............#........
.............#........
......................
......................
......................
...
```

REPL session (piped input, so no prompts are printed):

```console
$ printf 'let xs = [3, 1, 2]\nsort(xs)\nfn sq(n) {\n  return n * n\n}\nsq(xs[2])\nprint(nope)\n:quit\n' | hemara --repl
[1, 2, 3]
9
<repl>:1:7: error: undefined variable 'nope'
  |
1 | print(nope)
  |       ^^^^
```

Syntax check:

```console
$ hemara --check examples/life.hem
examples/life.hem: ok (16 top-level statements)
```

## Language notes

- Statements end at a newline or `;`. Inside `(...)` and `[...]` newlines are ignored. `//` starts a comment.
- Blocks need a separator between statements on the same line: `if n == 0 { return 0 }; return 1`, or put them on separate lines.
- Strings are double-quoted with `\n`, `\t`, `\r`, `\\`, `\"` and `\0` escapes, and cannot span lines. Indexing and `len` count Unicode characters.
- Only `nil` and `false` are falsy; `0` and `""` are truthy.
- `%` is floored like Python's (`-7 % 3` is `2`).
- `sort` orders numbers or strings in place.
- `break` and `continue` belong to the innermost loop of the current function.

## Benchmark

Recursive `fib(25)` ([`examples/bench_fib.hem`](examples/bench_fib.hem) and [`examples/bench_fib.py`](examples/bench_fib.py)), median wall time of 7 runs including startup, measured with [`bench.sh`](bench.sh) on one Linux x86-64 machine:

| Runtime | fib(25) | Median time |
| --- | --- | --- |
| Hemara 0.1.0 | 75025 | 813 ms |
| Python 3.13.5 | 75025 | 21 ms |

Hemara is a simple tree-walking interpreter, so on this call-heavy benchmark it is about 39 times slower than CPython. It is a small language for scripting and learning how interpreters work, not a fast one.

## Tests

```sh
blood check
blood lint
blood test
```

The suite has 31 tests covering arithmetic and precedence, comparisons and logic, strings and Unicode, variables and assignment, conditionals, loops with `break`/`continue`, recursion, closures, first-class functions, lists, maps, nested data, built-ins, syntax and runtime errors with line and column, error formatting, call-depth limits, REPL continuation detection, script arguments, `input` at end of input, and the output of the example scripts.

## Limits

- No modules or imports, no file I/O, no classes, no exceptions (errors stop the script).
- No garbage collection: lists, maps, functions and scopes stay allocated until the program ends.
- Recursion is limited to 150 nested calls.
- Numbers are 64-bit floats, so whole numbers are exact only up to 2^53.
- In the interactive REPL, `input()` reads raw terminal bytes, so line editing keys are not handled there.

## Name

The project started as "hemascript". That name is already used by [moulins/hemascript](https://github.com/moulins/hemascript), a small language that compiles to Minecraft commands, so it was renamed to Hemara before publishing.

## Related projects

Blood itself is a compiled language; Hemara is a separate, much smaller interpreted language written in Blood. It does not aim to run Blood code.

## License

MIT. See [LICENSE](LICENSE).
