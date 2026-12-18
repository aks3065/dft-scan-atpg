/////////////////////////////////////////////////////////////
// Created by: Synopsys DC Expert(TM) in wire load mode
// Version   : X-2025.06
// Date      : Thu Dec 17 16:31:14 2026
/////////////////////////////////////////////////////////////


module s27 ( CK, G0, G1, G2, G3, G17 );
  input CK, G0, G1, G2, G3;
  output G17;
  wire   n5, n6, n7, n8, n9, n10, n11, n12, n13;

  DFF_X1 G7_reg ( .D(n7), .CK(CK), .QN(n13) );
  DFF_X1 G6_reg ( .D(n6), .CK(CK), .QN(n12) );
  DFF_X1 G5_reg ( .D(n5), .CK(CK), .QN(n11) );
  AOI21_X1 U10 ( .B1(n13), .B2(n8), .A(G2), .ZN(n7) );
  INV_X1 U11 ( .A(G17), .ZN(n6) );
  AND2_X1 U12 ( .A1(G17), .A2(G0), .ZN(n5) );
  NAND2_X1 U13 ( .A1(n11), .A2(n9), .ZN(G17) );
  OAI21_X1 U14 ( .B1(n12), .B2(G0), .A(n10), .ZN(n9) );
  NAND3_X1 U15 ( .A1(n13), .A2(n8), .A3(G3), .ZN(n10) );
  INV_X1 U16 ( .A(G1), .ZN(n8) );
endmodule

