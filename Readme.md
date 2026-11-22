# RTL Design and Verification of a Set-Associative Cache Controller

## 1. Project Overview

This project focuses on the RTL design and functional verification of a configurable, set-associative cache controller using SystemVerilog.

The objective is to develop a cache architecture incrementally, beginning with address decoding and progressing towards tag storage, cache hit/miss detection, data storage, replacement policies, and controller operation.

The initial architecture is based on a **4 KB, 2-way set-associative cache** with a 16-byte cache line and a 32-bit address interface.

The design is being developed and simulated using AMD Vivado and SystemVerilog.

## 2. Cache Architecture

The initial cache configuration is:

| Parameter | Configuration |
|---|---:|
| Address width | 32 bits |
| Cache data capacity | 4 KB |
| Associativity | 2-way |
| Number of sets | 128 |
| Cache line size | 16 bytes |
| Data width | 32 bits |
| Words per cache line | 4 |
| Replacement policy | LRU (planned) |
| Write policy | Write-through (planned) |
| Write allocation | Write-allocate (planned) |

### 2.1 Cache Capacity Calculation

The total cache data capacity is determined by the number of sets, the number of ways per set, and the size of each cache line.

\[
C = S \times W \times L
\]

Where:

- \(C\) = Cache capacity in bytes
- \(S\) = Number of sets
- \(W\) = Number of ways
- \(L\) = Cache line size in bytes

For this design:

\[
C = 128 \times 2 \times 16
\]

\[
C = 4096 \text{ bytes} = 4 \text{ KB}
\]

Each way contains 128 cache lines, with each line storing 16 bytes.

Since the data width is 32 bits (4 bytes), each cache line contains:

\[
\frac{16}{4} = 4 \text{ words}
\]

The 4 KB capacity refers to data storage only. Tag bits, valid bits, and replacement metadata require additional storage.

## 3. Address Organisation

The cache uses a 32-bit byte-addressable memory address.

To access the cache, the address is divided into four fields:

| Address bits | Field | Width | Purpose |
|---|---|---:|---|
| [31:11] | Tag | 21 bits | Identifies the memory block |
| [10:4] | Set Index | 7 bits | Selects one of 128 cache sets |
| [3:2] | Word Offset | 2 bits | Selects one of four words |
| [1:0] | Byte Offset | 2 bits | Selects a byte within a word |

### 3.1 Tag

The tag identifies which main-memory block is currently stored in a cache line.

Multiple memory addresses can map to the same cache set. Therefore, the set index alone cannot determine whether the requested block is present.

The cache compares the requested address tag against the tags stored in the selected set.

A matching tag, together with a valid bit, indicates a cache hit.

### 3.2 Set Index

The cache contains 128 sets.

The set index is 7 bits wide because:

\[
\log_2(128) = 7
\]

The set index selects one of the 128 sets in the cache.

### 3.3 Word Offset

Each cache line contains four 32-bit words.

Therefore, two bits are required to select a word:

\[
\log_2(4) = 2
\]

### 3.4 Byte Offset

Each word contains four bytes.

Two bits are required to select an individual byte:

\[
\log_2(4) = 2
\]



The project will be developed in the following stages:

| Stage | Module / Feature | Objective |
|---|---|---|
| 1 | Address Decoder | Extract address fields |
| 2 | Tag Array | Store tags and valid bits |
| 3 | Tag Comparator | Detect cache hits and misses |
| 4 | Data Array | Store and retrieve cache-line data |
| 5 | LRU Replacement | Track and select replacement ways |
| 6 | Cache Controller FSM | Coordinate cache operations |
| 7 | Read Miss Handling | Fetch cache lines from memory |
| 8 | Write Policy | Implement write-through and write allocation |
| 9 | Integration | Integrate and verify the complete cache |



The main objectives of this project are:

- Develop a modular cache architecture using synthesizable SystemVerilog.
- Understand address mapping in set-associative caches.
- Implement tag storage and cache hit/miss detection.
- Design replacement logic and cache controller state machines.
- Verify individual RTL modules using simulation.
- Integrate the modules into a functional cache controller.
- Evaluate the design through synthesis and resource analysis.


Cache Lookup Datapath

The address decoder, tag array, and tag comparator have been integrated into a single cache lookup datapath.

The datapath accepts a 32-bit lookup address and performs the following operations:

Extracts the tag, set index, word offset, and byte offset.

Reads the corresponding set from both ways of the tag array.

Retrieves the stored tags and valid bits.

Compares the requested tag against both stored tags.

Generates individual way-hit signals and an overall cache hit/miss result.

A temporary tag-write interface is provided to preload cache entries for verification. This will eventually be replaced by the cache refill mechanism.

Integration verification:

Way 0 hit detection: Passed.

Way 1 hit detection: Passed.

Cache miss detection: Passed.

Invalid/empty set miss detection: Passed.

Word and byte offset extraction: Passed.

