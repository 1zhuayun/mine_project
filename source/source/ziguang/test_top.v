module ethernet_top(
  input 							   pix_clk			  ,
  input								   rstn_0				  ,
  input								   rstn_1				  ,
  input   							   vs_i				  ,
  input  							   de_i				  ,
  input 	  [15:0]				   i_rgb565			  ,
  output wire                          eth_rst_n_0        , //以太网复位信号
  input  wire                          eth_rgmii_rxc_0    ,
  input  wire                          eth_rgmii_rx_ctl_0 ,
  input  wire [3:0]                    eth_rgmii_rxd_0    , 
  
  output wire                          eth_rgmii_txc_0    ,
  output wire                          eth_rgmii_tx_ctl_0 ,
  output wire [3:0]                    eth_rgmii_txd_0  ,
  
  output wire                          eth_rst_n_1        , //以太网复位信号
  input  wire                          eth_rgmii_rxc_1  /* synthesis PAP_MARK_DEBUG="1" */   ,
  input  wire                          eth_rgmii_rx_ctl_1  /* synthesis PAP_MARK_DEBUG="1" */,
  input  wire [3:0]                    eth_rgmii_rxd_1    /* synthesis PAP_MARK_DEBUG="1" */ ,
  
  output wire                          eth_rgmii_txc_1   /* synthesis PAP_MARK_DEBUG="1" */ ,
  output wire                          eth_rgmii_tx_ctl_1 /* synthesis PAP_MARK_DEBUG="1" */,
  output wire [3:0]                    eth_rgmii_txd_1 /* synthesis PAP_MARK_DEBUG="1" */ , 
  
/*   output wire [15:0]                   img_x1             ,
  output wire [15:0]                   img_y1             ,
  output wire [15:0]   			   	   img_x2             ,
  output wire [15:0]   			       img_y2             ,  */  
  output wire							picture_data_vld/* synthesis PAP_MARK_DEBUG="1" */,
  output wire  [15:0]   			    picture_data   	 /* synthesis PAP_MARK_DEBUG="1" */ ,
 // output wire 							picture_rec_end /* synthesis PAP_MARK_DEBUG="1" */,
//  output wire 							eth_rx_de/* synthesis PAP_MARK_DEBUG="1" */,
  //output wire 							eth_rx_vs/* synthesis PAP_MARK_DEBUG="1" */,
  //output wire [15:0]					eth_rx_data/* synthesis PAP_MARK_DEBUG="1" */,
  output wire   						rgmii_clk_1






   );
   //UDP通信
//开发板MAC地址 00-11-22-33-44-55
parameter  BOARD_MAC_0 = 48'ha0_b1_c2_d3_e1_e1;     
//开发板IP地址 192.168.1.10     
parameter  BOARD_IP_0  = {8'd192,8'd168,8'd1,8'd11};

parameter  BOARD_MAC_1 = 48'ha0_b1_c2_d3_e4_e4;     
//开发板IP地址 192.168.1.10     
parameter  BOARD_IP_1  = {8'd192,8'd168,8'd1,8'd10};
//目的MAC地址 ff_ff_ff_ff_ff_ff
parameter  DES_MAC   = 48'hf8_0d_ac_1c_79_f5;
//parameter  DES_MAC   = 48'hff_ff_ff_ff_ff_ff;

//目的IP地址 192.168.1.102
parameter  DES_IP    = {8'd192,8'd168,8'd1,8'd105};
/* wire pix_clk;
wire locked; 
 pll pll_inst1 (
  .clkin1(clk),        // input
  .pll_lock(locked),    // output
  .clkout0(pix_clk)       // output
); 
reg [15:0]rstn_1ms;
    always @(posedge pix_clk)
    begin
    	if(!locked)
    	    rstn_1ms <= 16'd0;
    	else
    	begin
    		if(rstn_1ms == 16'h2710)
    		    rstn_1ms <= rstn_1ms;
    		else
    		    rstn_1ms <= rstn_1ms + 1'b1;
    	end
    end
    
    assign rstn_out = (rstn_1ms == 16'h2710);
	assign eth_rst_n_0 = rstn_out; */
/* wire rstn;
wire reset_n;
wire lock;
reg [1:0]Reset_reg=2'b0;
   always@(posedge pix_clk )
   Reset_reg<={Reset_reg[0],rst_board};
   assign reset_n=Reset_reg[1];
   reg [1:0]pll_lock_reg=2'b0;
   always@(posedge pix_clk )
   pll_lock_reg<={pll_lock_reg[0],pll_lock};
   assign lock=pll_lock_reg[1];
   assign rstn=(lock==1)?reset_n:1'd0; */
wire rec_pkt_done;
wire rec_en;
wire [7:0]rec_data;
wire [15:0]rec_byte_num;

assign eth_rst_n_0 = rstn_0;
assign eth_rst_n_1 = rstn_1;

/*  eth_img_rec eth_img_rec(
 .eth_rx_clk   (rgmii_clk_1  ),//input wire                         
 .rstn         (rstn_1    ),//input wire                         
 .udp_date_rcev(rec_data     ),//input wire [31: 0]   
 .udp_date_en  (rec_en       ),//input wire                         
 .img_data_en  (eth_rx_de  ),//output reg                         
 .img_data_vs  (eth_rx_vs  ),//output reg 
// .img_x1		  (img_x1)	,
// .img_y1		  (img_y1),
// .img_x2		  (img_x2),
// .img_y2		  (img_y2),                       
 .img_data     (eth_rx_data) //output reg [15: 0]   
 ); */
 
 udp_data
//#(
//parameter integer PIXEL_WIDTH = 32                                   ,
//parameter integer VIDEO_LENGTH = 16'd960                             ,
//parameter integer VIDEO_HIGTH  = 16'd540                             
//)
udp_data(
 .clk                 (rgmii_clk_1),              //时钟信号
  .rst_n               (rstn_1),                //复位信号，低电平有效                                               
  .rec_en              (rec_en),                   //UDP接收的数据使能信号
  //.picture_data_vld0   (picture_data_vld0),        //非480x272屏图片像素有效
  //.picture_data_vld1   (picture_data_vld1),        //480x272屏图片像素有效  
  //.lcd_id              (lcd_id),                   //LCD屏ID
  .picture_data_vld    (picture_data_vld),         //图片像素有效  
  .rec_data            (rec_data),
  .picture_rec_end      (picture_rec_end ),
       //以太网16位图片像素数据
  .picture_data        (picture_data)              //以太网16位图片像素数据
    );  
 
/*  //480mode
	 parameter X_WIDTH=4'd12;
     parameter Y_WIDTH=4'd12;
     parameter V_TOTAL = 12'd525;   // 总行数
 	 parameter V_FP    = 12'd9;     // 垂直前沿
	 parameter V_BP    = 12'd30;    // 垂直后沿
	 parameter V_SYNC  = 12'd6;     // 垂直同步脉冲宽度
	 parameter V_ACT   = 12'd480;   // 有效行数

	 parameter H_TOTAL = 12'd858;   // 每行总像素
	 parameter H_FP    = 12'd16;    // 水平前沿
	 parameter H_BP    = 12'd60;    // 水平后沿
	 parameter H_SYNC  = 12'd62;    // 水平同步脉冲宽度
	 parameter H_ACT   = 12'd720;   // 有效像素数
	 parameter HV_OFFSET = 12'd0; 	
wire i_vs;
wire i_hs;
wire i_de;
wire [11:0]act_x;
sync_vg  #(
        .X_BITS               (  X_WIDTH              ), 
        .Y_BITS               (  Y_WIDTH              ),
        .V_TOTAL              (  V_TOTAL              ),//                        
        .V_FP                 (  V_FP                 ),//                        
        .V_BP                 (  V_BP                 ),//                        
        .V_SYNC               (  V_SYNC               ),//                        
        .V_ACT                (  V_ACT                ),//                        
        .H_TOTAL              (  H_TOTAL              ),//                        
        .H_FP                 (  H_FP                 ),//                        
        .H_BP                 (  H_BP                 ),//                        
        .H_SYNC               (  H_SYNC               ),//                        
        .H_ACT                (  H_ACT                ) //                        
 
    ) sync_vg_inst_2(
                  .clk(pix_clk),
				  .rstn(rstn), 
                  .vs_out(i_vs),
                  .hs_out(i_hs),
                  .de_out(i_de),
				  .x_act(act_x),
				  .y_act()
);
wire [7:0]r;
wire [7:0]g;
wire [7:0]b;
wire vs;
wire hs;
wire de;
pattern_vg # (
		
                .X_BITS(X_WIDTH),
                .Y_BITS(Y_WIDTH),
				.H_ACT(H_ACT),
				.V_ACT(V_ACT)

)pattern_vg_inst_2(                 
										
                                    .rstn(rstn), 
                                    .pix_clk(pix_clk),
									.act_x(act_x),
                                    .vs_in(i_vs), 
                                    .hs_in(i_hs), 
                                    .de_in(i_de),
			
									.vs_out(vs), 
									.hs_out(hs), 
									.de_out(de),
									.r_out(r), 
									.g_out(g), 
									.b_out(b)
); */

/* wire [15:0]i_rgb565;
assign     i_rgb565        =    {r[7:3],g[7:2],b[7:3]};//{r,g,b}
wire vs_i;
wire de_i;
assign 	   vs_i =vs;
assign     de_i=de; */
//wire rgmii_clk_0;
wire tx_req;
wire udp_tx_done;
wire tx_start_en;
wire [31:0]tx_data;
wire [15:0]tx_byte_num;
 eth_img_pkt eth0_img_pkt(    
    .rst_n              (rstn_0            ), //input                    
    ////图像相关信号              
    .cam_pclk           (pix_clk         ), //input  图像时钟             
    .img_vsync          (vs_i            ), //input  帧同步               
    .img_data_en        (de_i            ), //input  de               
    .img_data           (i_rgb565        ), //input  [15:0]   //vesa_debug_data //eth0_img_data
    .transfer_flag      (1               ), //input    
/* 	.img_x1             (  16'h0001      ),
	.img_y1             (  16'h0002      ),
	.img_x2             (  16'h0004      ),
	.img_y2             (  16'h0008      ), */
    ////以太网相关信号
    .eth_tx_clk         (rgmii_clk_0     ), //input                          
    .udp_tx_req         (tx_req          ), //input                
    .udp_tx_done        (udp_tx_done     ), //input                
    .udp_tx_start_en    (tx_start_en     ), //output  reg          
    .udp_tx_data        (tx_data       ), //output       [31:0]  
    .udp_tx_byte_num    (tx_byte_num     )  //output  reg  [15:0]  
    ); 




udp_top                                             
   #(
    .BOARD_MAC_0     (BOARD_MAC_0),      //参数例化
    .BOARD_IP_0      (BOARD_IP_0 ),
	.BOARD_MAC_1     (BOARD_MAC_1),      //参数例化
    .BOARD_IP_1      (BOARD_IP_1 ),
    .DES_MAC       (DES_MAC  ),
    .DES_IP        (DES_IP   )
    )
u_udp_inst0(
    .rst_n_0         (rstn_0   ),  //input       复位信号，低电平有效  
    .rst_n_1         (rstn_1   ),	
    //GMII接口                                
    .gmii_rx_clk   (rgmii_clk_1         ),  //input       GMII接收数据时钟                    
    .gmii_rx_dv    (mac_rx_data_valid_1 ),  //input       GMII输入数据有效信号                
    .gmii_rxd      (mac_rx_data_1       ),  //input [7:0] GMII输入数据                              
    .gmii_tx_clk   (rgmii_clk_0         ),  //input       GMII发送数据时钟            
    .gmii_tx_en    (mac_tx_data_valid_0 ),  //output      GMII输出数据有效信号                  
    .gmii_txd      (mac_tx_data_0       ),  //output[7:0] GMII输出数据              
    //用户接口                                  
    .rec_pkt_done  (        ),  //output      以太网单包数据接收完成信号          
    .rec_en        (rec_en              ),  //output      以太网接收的数据使能信号            
    .rec_data      (rec_data            ),  //output[7:0]以太网接收的数据                    
    .rec_byte_num  (rec_byte_num        ),  //output[15:0]以太网接收的有效字节数 单位:byte  
    
    .tx_start_en   (tx_start_en         ),  //input       以太网开始发送信号                  
    .tx_data       (tx_data             ),  //input [31:0]以太网待发送数据                    
    .tx_byte_num   (tx_byte_num         ),  //input [15:0]以太网发送的有效字节数 单位:byte   
    .des_mac       (DES_MAC             ),  //input [47:0]发送的目标MAC地址            
    .des_ip        (DES_IP              ),  //input [31:0]发送的目标IP地址              
    .tx_done       (udp_tx_done         ),  //output      以太网发送完成信号                  
    .tx_req        (tx_req              )   //output      读数据请求信号                      
    );

/* udp_top                                             
   #(
    .BOARD_MAC     (BOARD_MAC_1),      //参数例化
    .BOARD_IP      (BOARD_IP_1 ),
    .DES_MAC       (DES_MAC  ),
    .DES_IP        (DES_IP   )
    )
u_udp_inst1(
    .rst_n         (rstn_1   ),  //input       复位信号，低电平有效            
    //GMII接口                                
    .gmii_rx_clk   (rgmii_clk_1         ),  //input       GMII接收数据时钟                    
    .gmii_rx_dv    (mac_rx_data_valid_1 ),  //input       GMII输入数据有效信号                
    .gmii_rxd      (mac_rx_data_1       ),  //input [7:0] GMII输入数据                              
    .gmii_tx_clk   (rgmii_clk_1         ),  //input       GMII发送数据时钟            
    .gmii_tx_en    (mac_tx_data_valid_1 ),  //output      GMII输出数据有效信号                  
    .gmii_txd      (mac_tx_data_1       ),  //output[7:0] GMII输出数据              
    //用户接口                                  
    .rec_pkt_done  (rec_pkt_done_1        ),  //output      以太网单包数据接收完成信号          
    .rec_en        (rec_en_1              ),  //output      以太网接收的数据使能信号            
    .rec_data      (rec_data_1            ),  //output[31:0]以太网接收的数据                    
    .rec_byte_num  (rec_byte_num_1        ),  //output[15:0]以太网接收的有效字节数 单位:byte  
    
    .tx_start_en   (tx_start_en_1         ),  //input       以太网开始发送信号                  
    .tx_data       (tx_data_1             ),  //input [31:0]以太网待发送数据                    
    .tx_byte_num   (tx_byte_num_1         ),  //input [15:0]以太网发送的有效字节数 单位:byte   
    .des_mac       (DES_MAC             ),  //input [47:0]发送的目标MAC地址            
    .des_ip        (DES_IP              ),  //input [31:0]发送的目标IP地址              
    .tx_done       (udp_tx_done_1         ),  //output      以太网发送完成信号                  
    .tx_req        (tx_req_1              )   //output      读数据请求信号                      
    ); */
wire mac_rx_data_valid_0;
wire  [7:0]mac_rx_data_0;
wire mac_tx_data_valid_0;
wire  [7:0]mac_tx_data_0;	
//ETH0_GMII_RGMII
gmii_to_rgmii eth0_gmii_to_rgmii(
   .rgmii_clk             (rgmii_clk_0       ),    // output GMII时钟，供数据使用      
   .rst                   (rstn_0         ),    // input        
    //mac输入的数据由gmii转化为rgmii，时钟为rgmii_clk
   .mac_tx_data_valid     (mac_tx_data_valid_0),    // input        
   .mac_tx_data           (mac_tx_data_0      ),    // input [7:0]  
    //eth输入的数据由rgmii转化为gmii，时钟为rgmii_clk
   .mac_rx_error          (mac_rx_error_0     ),    //output reg       
   .mac_rx_data_valid     (mac_rx_data_valid_0),    //output reg       
   .mac_rx_data           (mac_rx_data_0      ),    //output reg [7:0] 
   //eth接收                
   .rgmii_rxc             (eth_rgmii_rxc_0    ),    //input        
   .rgmii_rx_ctl          (eth_rgmii_rx_ctl_0 ),    //input        
   .rgmii_rxd             (eth_rgmii_rxd_0    ),    //input [3:0]  
   //eth发送                                    
   .rgmii_txc             (eth_rgmii_txc_0    ),    //output       
   .rgmii_tx_ctl          (eth_rgmii_tx_ctl_0 ),    //output       
   .rgmii_txd             (eth_rgmii_txd_0    )     //output [3:0] 
);

wire mac_rx_data_valid_1/* synthesis PAP_MARK_DEBUG="1" */;
wire  [7:0]mac_rx_data_1/* synthesis PAP_MARK_DEBUG="1" */;
wire mac_tx_data_valid_1;
wire  [7:0]mac_tx_data_1;

gmii_to_rgmii eth1_gmii_to_rgmii(
   .rgmii_clk             (rgmii_clk_1       ),    // output GMII时钟，供数据使用      
   .rst                   (rstn_1         ),    // input        
    //mac输入的数据由gmii转化为rgmii，时钟为rgmii_clk
   .mac_tx_data_valid     (mac_tx_data_valid_1),    // input        
   .mac_tx_data           (mac_tx_data_1     ),    // input [7:0]  
    //eth输入的数据由rgmii转化为gmii，时钟为rgmii_clk
   .mac_rx_error          (mac_rx_error_1    ),    //output reg       
   .mac_rx_data_valid     (mac_rx_data_valid_1),    //output reg       
   .mac_rx_data           (mac_rx_data_1     ),    //output reg [7:0] 
   //eth接收                
   .rgmii_rxc             (eth_rgmii_rxc_1   ),    //input        
   .rgmii_rx_ctl          (eth_rgmii_rx_ctl_1),    //input        
   .rgmii_rxd             (eth_rgmii_rxd_1   ),    //input [3:0]  
   //eth发送                                    
   .rgmii_txc             (eth_rgmii_txc_1   ),    //output       
   .rgmii_tx_ctl          (eth_rgmii_tx_ctl_1),    //output       
   .rgmii_txd             (eth_rgmii_txd_1   )     //output [3:0] 
);
	
endmodule