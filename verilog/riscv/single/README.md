# RISC-V Single

![](./riscv.png)

Test program
The testbench will load the following program directly into your instruction memory.
```
Address	    Instruction         Expected result
0x00	    ADDI x2, x0, 5	    x2 = 5
0x04	    ADDI x3, x0, 10	    x3 = 10
0x08	    ADD x4, x2, x3	    x4 = 15
0x0C	    SUB x5, x3, x2	    x5 = 5
0x10	    SW x4, 0(x0)	    MEM[0] = 15
0x14	    LW x6, 0(x0)	    x6 = 15
0x18	    BEQ x4, x4, 8	    Branch taken
0x1C	    ADDI x7, x0, 99	    Skipped
0x20	    ADDI x7, x0, 7	    x7 = 7
``` 