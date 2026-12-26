
`timescale 1ns/1ps

module tb_riscv;

    reg clk;
    reg rst;

    wire [31:0] writedata;

    // DUT
    mips dut (
        .clk(clk),
        .rst(rst),
        .writedata(writedata)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // VCD waveform dump
    initial begin
        $dumpfile("riscv_wave.vcd");
        $dumpvars(0, tb_riscv);
    end

    // Test program
    initial begin

        // Hold processor in reset
        rst = 0;

        // Wait for initialization
        #1;

        // Initialize instruction memory
        dut.fetch.inst_mem[0] = 32'h00500113; // addi x2,x0,5
        dut.fetch.inst_mem[1] = 32'h00a00193; // addi x3,x0,10
        dut.fetch.inst_mem[2] = 32'h00310233; // add  x4,x2,x3
        dut.fetch.inst_mem[3] = 32'h402182b3; // sub  x5,x3,x2
        dut.fetch.inst_mem[4] = 32'h00402023; // sw   x4,0(x0)
        dut.fetch.inst_mem[5] = 32'h00002303; // lw   x6,0(x0)
        dut.fetch.inst_mem[6] = 32'h00420463; // beq  x4,x4,8
        dut.fetch.inst_mem[7] = 32'h06300393; // addi x7,x0,99
        dut.fetch.inst_mem[8] = 32'h00700393; // addi x7,x0,7

        // Reset for two clock cycles
        repeat (2) @(posedge clk);

        // Release reset
        @(negedge clk);
        rst = 1;

        // Execute nine instructions/slots
        repeat (9) begin
            @(posedge clk);
            #1;

            $display(
                "TIME=%0t PC=%h INST=%h ALU=%h WB=%h",
                $time,
                dut.fetch.pc,
                dut.inst,
                dut.aluout,
                writedata
            );
        end

        // Allow final updates to settle
        #2;

        $display("\n==============================");
        $display("       REGISTER RESULTS");
        $display("==============================");

        $display("x2 = %0d", dut.decode.Registers.reg_bank[2]);
        $display("x3 = %0d", dut.decode.Registers.reg_bank[3]);
        $display("x4 = %0d", dut.decode.Registers.reg_bank[4]);
        $display("x5 = %0d", dut.decode.Registers.reg_bank[5]);
        $display("x6 = %0d", dut.decode.Registers.reg_bank[6]);
        $display("x7 = %0d", dut.decode.Registers.reg_bank[7]);

        $display("\n==============================");
        $display("       MEMORY RESULTS");
        $display("==============================");

        $display("MEM[0] = %0d", dut.memory.memory[0]);

        // Assertions
        $display("\n==============================");
        $display("       TEST RESULTS");
        $display("==============================");

        if (dut.decode.Registers.reg_bank[2] == 5)
            $display("PASS: ADDI x2");
        else
            $display("FAIL: ADDI x2");

        if (dut.decode.Registers.reg_bank[3] == 10)
            $display("PASS: ADDI x3");
        else
            $display("FAIL: ADDI x3");

        if (dut.decode.Registers.reg_bank[4] == 15)
            $display("PASS: ADD");
        else
            $display("FAIL: ADD");

        if (dut.decode.Registers.reg_bank[5] == 5)
            $display("PASS: SUB");
        else
            $display("FAIL: SUB");

        if (dut.memory.memory[0] == 15)
            $display("PASS: SW");
        else
            $display("FAIL: SW");

        if (dut.decode.Registers.reg_bank[6] == 15)
            $display("PASS: LW");
        else
            $display("FAIL: LW");

        if (dut.decode.Registers.reg_bank[7] == 7)
            $display("PASS: BEQ and branch target");
        else
            $display("FAIL: BEQ and branch target");

        if (dut.decode.Registers.reg_bank[7] != 99)
            $display("PASS: Branch skipped instruction");
        else
            $display("FAIL: Branch did not skip instruction");

        $display("==============================");

        $finish;
    end

    // Timeout protection
    initial begin
        #500;
        $display("ERROR: Simulation timeout!");
        $finish;
    end

endmodule
