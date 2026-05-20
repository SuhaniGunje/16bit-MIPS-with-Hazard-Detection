`timescale 1ns/1ps

module $_NOT_(input A, output Y); assign Y=~A; endmodule
module $_AND_(input A,B, output Y); assign Y=A&B; endmodule
module $_OR_(input A,B, output Y); assign Y=A|B; endmodule
module $_XOR_(input A,B, output Y); assign Y=A^B; endmodule
module $_XNOR_(input A,B, output Y); assign Y=~(A^B); endmodule
module $_NAND_(input A,B, output Y); assign Y=~(A&B); endmodule
module $_NOR_(input A,B, output Y); assign Y=~(A|B); endmodule
module $_ANDNOT_(input A,B, output Y); assign Y=A&(~B); endmodule
module $_ORNOT_(input A,B, output Y); assign Y=A|(~B); endmodule
module $_MUX_(input A,B,S, output Y); assign Y=S?B:A; endmodule
module $_NMUX_(input A,B,S, output Y); assign Y=~(S?B:A); endmodule

module $_DFF_P_  (input C,D, output reg Q); always @(posedge C) Q<=D; endmodule
module $_DFF_N_  (input C,D, output reg Q); always @(negedge C) Q<=D; endmodule
module $_DFFE_PP_(input C,E,D, output reg Q); always @(posedge C) if(E) Q<=D; endmodule
module $_DFF_PP0_(input C,R,D, output reg Q); always @(posedge C or posedge R) Q<=(R?1'b0:D); endmodule
module $_DFF_PN0_(input C,R,D, output reg Q); always @(posedge C or negedge R) Q<=(!R?1'b0:D); endmodule
module $_DFFE_PP0P_(input C,E,R,D, output reg Q); always @(posedge C or posedge R) Q<=(R?1'b0:(E?D:Q)); endmodule
module $_DFFE_PN0P_(input C,E,R,D, output reg Q); always @(posedge C or negedge R) Q<=(!R?1'b0:(E?D:Q)); endmodule
module $_DLATCH_P_(input E,D, output reg Q); always @(*) if(E) Q<=D; endmodule
module $_MUX4_(input A,B,C,D,S,T, output Y); assign Y=T?(S?D:C):(S?B:A); endmodule
module $_MUX8_(input A,B,C,D,E,F,G,H,S,T,U, output Y); assign Y=U?(T?(S?H:G):(S?F:E)):(T?(S?D:C):(S?B:A)); endmodule
