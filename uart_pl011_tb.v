`timescale 1ns/1ps

module uart_pl011_tb();

    reg PLCK;
    reg PRESETn;
    reg PSEL;
    reg PENABLE;
    reg PWRITE;
    reg [11:2] PADDR;
    reg [15:0] PWDATA;
    reg UARTCLK;
    wire [15:0] PRDATA;

    wire UARTTXD;
    wire nSIROUT;
    reg UARTRXD;
    reg SIRIN;

    uart_pl011 dut (
        .PLCK(PLCK), 
        .PRESETn(PRESETn), 
        .PSEL(PSEL), 
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .UARTCLK(UARTCLK),
        .PRDATA(PRDATA),
        .UARTTXD(UARTTXD),
        .nSIROUT(nSIROUT),
        .UARTRXD(UARTRXD),
        .SIRIN(SIRIN));


    always #10 PLCK <= ~PLCK;

    always #10 UARTCLK <= ~UARTCLK;
    initial begin

    PLCK = 0;
    PRESETn = 0;
    PSEL = 0;
    PENABLE = 0;
    PWRITE = 0;
    [11:2] PADDR = 0;
    [15:0] PWDATA = 0;
    UARTCLK = 0;

    UARTRXD = 0;
    SIRIN = 0;
    
    end

    task apbWrite; //Task ghi dữ liệu vào thanh ghi thông qua apb interface
        input [15:0] data;
        input [11:2] addr;   

        begin 
            @(posedge PCLK);
            PSEL = 1;
            PENABLE = 0;
            PWRITE = 0;
            PADDR <= addr; #1
            PWDATA <= data; #1
            @(posedge PLCK);
            PENABLE = 1;
            PWRITE = 1;
            #5000;
            @(posedge PCLK);
            PSEL = 0;
            PENABLE =0;
        end
    endtask

    task apbRead; //Task đọc dữ liệu vào thanh ghi thông qua apb interface
        output [15:0] data;
        input [11:2] addr;
        begin 
            @(posedge PCLK);
            PSEL = 1;
            PENABLE = 0;
            PWRITE = 0;
            PADDR <= addr; #1
            data <= PRDATA; #1
            @(posedge PCLK);
            PENABLE = 1;
            #5000;
            @(posedge PCLK);
            PSEL = 0;
            PENABLE = 0;
        end
    endtask
    

    initial begin
        reg [15:0] dataRead;
        PRESETn = 0; #1000
        PRESETn = 1;
        $display("Test starting: \n Write Operation: ");
        apbWrite(16'h0060 ,10'h0b); 
        //bật và ghi dữ liệu vào thanh ghi UARTLCR_H
        // address = 0x02c, data 16'0060 là truyền dữ liệu 8bit, không bit parity 
        // 12'h00c = 0000 0010 1100
        // vì addr = [11:2] => 00 0000 1011 => 10'h0b
        apbWrite(16'h1d05,10'h0c);  
        //bật và ghi dữ liệu vào thanh ghi UARTCR
        // address = 0x02c, data 16'0060 là truyền dữ liệu 8bit, không bit parity 
        //addr = 12'b030 = 0000 0011 0000
        // vì addr = [11:2] => 00 0000 1100 => 10'h0c
        $display("Write done! \n Starting reading operation: ");
        apbRead(dataRead, 10'h0b); //Đọc lại dữ liệu đã ghi vào UARTLCR_H
        if (dataRead == 16'h0060) $display("Test W/R pass, data = %b", dataRead);
        else    $display("Test W/R failed, data = 16'h006, dataReceive = %b", dataRead);
        
        apbRead(dataRead, 10'h0c); //Đọc lại dữ liệu đã ghi vào UARTCR
        if (dataRead == 16'h1d05) $display("Test W/R pass, data = %b", dataRead);
        else    $display("Test W/R failed, data = 16'h006, dataReceive = %b", dataRead);

        $display("Test done!");
        $finish;       

    end

    initial begin
        $dumpfile("uart_pl001_tb.vcd");
        $dumpvars(0, uart_pl001_tb);
    end



endmodule

