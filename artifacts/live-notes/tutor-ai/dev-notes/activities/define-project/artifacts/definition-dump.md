This repo intends to gradually build and maintain
a customized learning and reference book on LLVM and its tools and libraries.

## Qualities of the book

1. The concepts, facts and resources used should be easy to update
   with new LLVM commits in the future.
2. Compiler theory is mapped to concrete source snippets in LLVM.
3. Clear definition of data and operations on it. The data should be clearly defined.
   For example, at a high level there is a translation unit which breaks down
   to a Clang AST, then LLVM IR, then the Selection DAG, ISel down to the assembly and machine code.
   At another level, there are nodes in the AST and C++ classes or td files that define them.
   The nature of operations done on the data with concrete examples of prominant ones.
4. A complete end-to-end picture from the highest level, to lower level of details.
   The high level picture should treat the lower levels as black boxes
   with well defined interfaces with well defined inputs and outputs.
5. Use of lots of diagrams and flow charts.
6. Clear coverage of the core of LLVM upon which everything is built.
   The book tries to create this "core" mental model and how things are build
   around this core.
7. with chapter(s) that show how certain
   features are broken down into the different phases of the compiler,
   both theoretically and due to the specific structure of LLVM.
8. Use of lots of refernces from the source code, and standard documents.
9. Focus on C11 standard, with some explanation about C++ support.
10. Clear coverage of smaller implementation sub-systems like command line options,
    common data structures, coding convention, use of td files etc.
11. Encourages users to try out the features with instructions on how to use the
    command line and specific options for the features.

## The book helps answer the following "Whats?"

1. What is the data?
   - input and the output
   - high level meaning and scope of the data
   - data elements and their use.
2. What operations are performed on the data?
   - high level nature and scope of the operations
   - main operations to keep in mind
3. What data and operations can be excluded while keeping the compiler correct?
   - Separate out optional and necesary parts of a Compiler
   - The bare minimum core of the compiler upon which the 'addon' optimizations attach
4. What is the entry and exit of each phase or operation in the source?
5. What are the command line options (and their combination) to influence specific data and operations?
6. What is the design mantra and conventions, data structure, patterns used extensively in LLVM?
7. What is the right process to learn LLVM in small increments and to form the larger level picture
   which helps slowly plug in the lower level details to the tree of understanding so that the details
   are not lost due to the "uncorrelated" mental picture.
8. What are the core patterns and processes that can help me quickly grasp the LLVM infra
   -- specially its LLVM IR infra and the lowering of the IR to machine instructions?
   -- the RISCV backend and target specific hooks, instructions, scheduling model etc.
9. What is the minimal subset of the LLVM infra that I should know
   to be able to split a new problem into pieces that can be mapped
   to the different components and tools of LLVM?
10. What components of the LLVM system does the new problem's solution map to?
11. What is the reason behind a bug or behavior observed? How to map it to the correct component?
   

## The Resources (that need to be referred and possibly kept locally for quick reference)
1. C11 Standard (with Clang and GNU extensions)
2. ELF Standard
3. Compiler Theory
4. Tool documentations like the linker script etc.

