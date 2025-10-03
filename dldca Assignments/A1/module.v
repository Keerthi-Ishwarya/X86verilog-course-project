module getNextState (
    input [2:0] currentState,
    output [2:0] nextState
);
assign nextState[0]=~currentState[0];
assign nextState[1]=currentState[1]^currentState[0];
assign nextState[2]=~currentState[2]&currentState[1]&currentState[0]|~currentState[1]&currentState[2]|currentState[2]&currentState[1]&~currentState[0];
    
endmodule

module threeBitCounter (
    input clk,
    input reset,
    output reg [2:0] count  
);
 wire [2:0] ns ;
 
getNextState u1 (
.currentState(count) , 
.nextState(ns) 
) ; 


always @(posedge clk) begin
    count <= (~{3{reset}}) & ns;  
end


endmodule

module counterToLights (
    input [2:0] count,
    output [2:0] rgb
);

assign rgb[2]=(count[2]&(~count[1]))|(~count[0])&(~count[1])&(~count[2])|count[1]&count[0]&(~count[2]);
assign rgb[1]=(~count[1])&(~count[2])|count[2]&(~count[1])&(~count[0])|count[1]&(~count[2])&(~count[0]);
assign rgb[0]=count[1]&(~count[0])|count[2]&(~count[1])&(count[0])|(~count[0])&(~count[1])&(~count[2]);

endmodule


module rgbLighter (
    input clk,
    input reset,
    output reg [2:0] rgb
);
wire [2:0] rgbout;
wire [2:0] out;


threeBitCounter u2(
    .clk(clk),
    .reset(reset),
    .count(out)
);

counterToLights u3(
    .count(out),
    .rgb(rgbout)
);
always@(*) begin
rgb=rgbout;
end
endmodule
