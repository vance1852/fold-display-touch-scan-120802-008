`timescale 1ns/1ps
// 两侧采样时刻及原空间坐标由触摸台架提供。
module touch_endpoint_tb;
    reg clk=0, crossing, left=0,right=0, pose=0, reset_side=0;
    integer t,t_a,t_b,frame_number,shared_x0,shared_x1,gap=0;
    always #5 clk=~clk;
    initial begin
        crossing=$test$plusargs("crossing");
        $dumpfile("out/endpoint.vcd"); $dumpvars(0,touch_endpoint_tb);
        for(t=0;t<384;t=t+1) begin
            @(negedge clk);
            frame_number=t/64;
            left=t%64==12;
            right=t%64==(crossing ? 22:16);
            pose=t==206;
            reset_side=crossing && t==208;
            if(left) t_a=t;
            if(right) begin
                t_b=t;
                gap=t_b-t_a;
                shared_x0=1000+4*frame_number;
                shared_x1=crossing ? 1023-4*frame_number : shared_x0+31;
                $display("帧=%0d 双侧拍差=%0d 归一后坐标载荷=%0d,%0d",frame_number,gap,shared_x0,shared_x1);
            end
            if(pose || reset_side)
                $display("交接活动 姿态=%0d 单侧复位=%0d 拍=%0d",pose,reset_side,t);
        end
        if(gap!=(crossing ? 10:4)) $finish_and_return(1);
        $finish;
    end
endmodule
