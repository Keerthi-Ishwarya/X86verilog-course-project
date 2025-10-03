module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);
wire [63:0] somekey[0:10];
wire [63:0] state[0:10];
assign somekey[0]=secretKey;



AddRoundKey ar(
    .currentState(plaintext),
    .nextState(state[0]),
    .roundKey(secretKey)
);

genvar i;
generate
    for(i=0;i<10;i=i+1)begin
        NextKey nk(
            .currentKey(somekey[i]),
            .nextKey(somekey[i+1])

        );
        Round r(
            .currentState(state[i]),
            .nextState(state[i+1]),
            .roundKey(somekey[i+1])

        );
      
    end
endgenerate
assign ciphertext=state[10];


endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);


wire [63:0] sboxout;
wire [63:0] nextstateshift;



SBox x1(
    .in(currentState[63:60]),
    .out(sboxout[63:60])
);
SBox x2(
    .in(currentState[59:56]),
    .out(sboxout[59:56])
);
SBox x3(
    .in(currentState[55:52]),
    .out(sboxout[55:52])
);
SBox x4(
    .in(currentState[51:48]),
    .out(sboxout[51:48])
);

SBox x5(
    .in(currentState[47:44]),
    .out(sboxout[47:44])
);
SBox x6(
    .in(currentState[43:40]),
    .out(sboxout[43:40])
);
SBox x7(
    .in(currentState[39:36]),
    .out(sboxout[39:36])
);
SBox x8(
    .in(currentState[35:32]),
    .out(sboxout[35:32])
);

SBox x9(
    .in(currentState[31:28]),
    .out(sboxout[31:28])
);
SBox x10(
    .in(currentState[27:24]),
    .out(sboxout[27:24])
);
SBox x11(
    .in(currentState[23:20]),
    .out(sboxout[23:20])
);
SBox x12(
    .in(currentState[19:16]),
    .out(sboxout[19:16])
);

SBox x13(
    .in(currentState[15:12]),
    .out(sboxout[15:12])
);
SBox x14(
    .in(currentState[11:8]),
    .out(sboxout[11:8])
);
SBox x15(
    .in(currentState[7:4]),
    .out(sboxout[7:4])
);
SBox x16(
    .in(currentState[3:0]),
    .out(sboxout[3:0])
);

ShiftRows u2(
    .currentState(sboxout),
    .nextState(nextstateshift)
);
AddRoundKey u3(
    .currentState(nextstateshift),
    .nextState(nextState),
    .roundKey(roundKey)
);



endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);
assign out[3]=(~in[3])&(~in[2])&(~in[1])&in[0]|(~in[3])&(~in[1])&(~in[0])&in[2]|in[2]&in[1]&(~in[3])|in[3]&in[2]&in[0]|in[3]&(~in[2])&(~in[1])&(~in[0])|in[3]&(~in[2])&in[1]&in[0];
assign out[2]=(~in[3])&(~in[1])&(~in[0])|(~in[3])&(~in[2])&in[1]&in[0]|(~in[3])&in[2]&in[1]&(~in[0])|in[3]&in[2]&(~in[1])|in[3]&(~in[2])&in[1];
assign out[1]=(~in[3])&(~in[2])&(~in[1])&(~in[0])|(~in[1])&in[0]|in[2]&(~in[3])&in[1]&(~in[0])|in[3]&(~in[2])&(~in[0]);
assign out[0]=(~in[3])&in[2]&(~in[0])|in[0]&(~in[3])&(~in[1])|in[3]&in[2]&in[1]&in[0]|in[3]&in[2]&(~in[1])&(~in[0])|in[3]&in[1]&(~in[0]);

endmodule

module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);


assign nextKey={currentKey[59:0],currentKey[63:60]};

endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);
    assign nextState[63:60]= currentState[59:56] ;
    assign nextState[59:56]= currentState[55:52] ;
    assign nextState[55:52]= currentState[51:48] ;
    assign nextState[51:48]= currentState[63:60] ;

    assign nextState[47:44]= currentState[39:36] ;
    assign nextState[43:40]= currentState[35:32] ;
    assign nextState[39:36]= currentState[47:44] ;
    assign nextState[35:32]= currentState[43:40] ;

    assign nextState[31:28]= currentState[19:16] ;
    assign nextState[27:24]= currentState[31:28] ;
    assign nextState[23:20]= currentState[27:24] ;
    assign nextState[19:16]= currentState[23:20] ;

    assign nextState[15:12]= currentState[15:12] ;
    assign nextState[11:8]= currentState[11:8] ;
    assign nextState[7:4]= currentState[7:4] ;
    assign nextState[3:0]= currentState[3:0] ;

endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
assign nextState=currentState^roundKey;

endmodule
