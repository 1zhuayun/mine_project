//****************************************Copyright (c)***********************************//
//原子哥在线教学平台：www.yuanzige.com
//技术支持：www.openedv.com
//淘宝店铺：http://openedv.taobao.com
//关注微信公众平台微信号："正点原子"，免费获取ZYNQ & FPGA & STM32 & LINUX资料。
//版权所有，盗版必究。
//Copyright(C) 正点原子 2018-2028
//All rights reserved
//----------------------------------------------------------------------------------------
// File name:           udp_data
// Last modified Date:  2020/05/04 9:19:08
// Last Version:        V1.0
// Descriptions:        udp数据处理模块
//                      
//----------------------------------------------------------------------------------------
// Created by:          正点原子
// Created date:        2019/05/04 9:19:08
// Version:             V1.0
// Descriptions:        The original version
//
//----------------------------------------------------------------------------------------
//****************************************************************************************//

module udp_data(
    input               clk,                    //时钟信号
    input               rst_n,                  //复位信号，低电平有效
    
    input               rec_en,                 //UDP接收的数据使能信号
    input       [7:0]   rec_data,               //以太网图片像素16数据
    //input               picture_data_vld1,      //以太网800x460裁剪后像素数据有效信号
    //input       [15:0]  lcd_id,                 //LCD ID
    output              picture_data_vld,       //以太网图片像素数据有效信号
	output reg 			picture_rec_end,
   // output              picture_data_vld0,      //以太网800x460完整图片像素数据有效信号
    output reg  [15:0]  picture_data            //以太网图片像素16数据
    );
  
//reg define
reg rec_en_cnt  ;  

//wire define
wire rec_en_t   ;
wire picture_data_vld0;
//*****************************************************
//**                    main code
//*****************************************************
//判断屏幕如果是480x272则将裁剪的像素数据有效赋值给像素数据有效信号，否则不裁剪
//assign  = (lcd_id==16'h4342)? picture_data_vld1:picture_data_vld0;
//产生以太网16位图片像素数据有效信号
assign rec_en_t = (rec_en & rec_en_cnt)? 1'b1:1'b0;
assign picture_data_vld0 = rec_en_t? 1'b1:1'b0;
reg [31:0]cnt /* synthesis syn_keep="1" */; 
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin  
        cnt <= 0;
    end
    else if(picture_data_vld0)
        cnt <= cnt + 1 ; 
    else 
        cnt <= cnt ;  
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin  
        rec_en_cnt <= 0;
    end
    else if(rec_en)
        rec_en_cnt <= rec_en_cnt + 1 ; 
    else 
        rec_en_cnt <= rec_en_cnt ;  
end
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin  
        picture_data <= 0;
    end
    else if(rec_en & rec_en_cnt)
        picture_data[7:0] <= rec_data ;
    else if(rec_en) 
        picture_data[15:8] <= rec_data ;
    else
        picture_data <= picture_data ;
end
    
/* endmodule
module picture_tailor(
    input                 gmii_rx_clk          ,  //cmos 数据像素时钟
    input                 sys_rst_n            ,  //复位信号                    
    input                 picture_data_vld0    ,    
    //用户接口  
    output                picture_data_vld1    ,                           
    output   reg [10:0]  picture_data_cntx     ,
    output   reg [10:0]  picture_data_cnty         //数据有效使能信号         
    ); */
    
//*****************************************************
//**                    main code
//*****************************************************

assign picture_data_vld = ((0 <= picture_data_cntx) && 
    (picture_data_cntx< 960) && (0 <= picture_data_cnty) 
    && (picture_data_cnty < 540) && picture_data_vld0)?1'b1:1'b0;
reg [10:0]  picture_data_cntx /* synthesis syn_keep="1" */    ;
reg [10:0]  picture_data_cnty /* synthesis syn_keep="1" */	;
//对整个图片像素点横坐标进行计数
always@ (posedge clk or negedge rst_n) begin
    if(!rst_n) 
        picture_data_cntx <= 11'd0;
    else if(picture_data_vld)begin
        if(picture_data_cntx == 960 - 1'b1)
            picture_data_cntx <= 11'd0;
        else
            picture_data_cntx <= picture_data_cntx + 1'b1;           
    end
end
reg [20:0]picture_data_cnt;
//对整个图片像素点纵坐标进行计数
always@ (posedge clk or negedge rst_n) begin
    if(!rst_n)begin 
        picture_data_cnty <= 11'd0;
		picture_rec_end <=1'b0;
	end
    else if(picture_data_vld)  begin
		picture_rec_end <=1'b0;
        if(picture_data_cntx == 960 - 1'b1) begin
            if(picture_data_cnty ==540 - 1'b1)begin
				picture_rec_end <=1'b1;
                picture_data_cnty <= 11'd0;
				end
            else begin
                picture_data_cnty <= picture_data_cnty + 1'b1;
				
				end
        end
    end    
end
endmodule