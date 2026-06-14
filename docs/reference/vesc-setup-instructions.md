# UCSD VESC Setup Instructions

Version 2.0 \- 30Dec2022

The instructions below are for different versions for the VESC, pay attention on what you  
have. Choosing the incorrect version of a VESC when you update the firmware may damage  
the VESC.

We will use a software called VESC Tool to upgrade the firmware in the VESC and  
also to measure parameters from the Brushless DC (BLDC) motors sensored or not.

Place the robot on the class provided stand. The wheels of the robot should be clear to spin  
Place the robot on the class provided stand. The wheels of the robot should be clear to spin  
Place the robot on the class provided stand. The wheels of the robot should be clear to spin  
Place the robot on the class provided stand. The wheels of the robot should be clear to spin

**No, this was not a typo repeating the same txt. Place the robot on the class provided stand. The wheels of the robot should be clear to spin.** 

You need to power the VESC with the same battery you plan to use on your robot.  
You need a longer uUSB cable, or a USB extension cable, to connect the VESC to your host  
PC so your host PC. Talk to the instructor if you need a longer uSD cable than the one  
provided at the class.

If the VESC is connected to your SBC, disconnect it and connect to the Host PC using a uSD  
cable.

Be careful so your host PC or other parts are not in contact with the wheels of the robot; they will spin. 

Let’s all use the same VESC tools and the related firmware version to minimize differences between the robots used in  the class. [Please get the VESC tools from here](https://drive.google.com/drive/folders/1m_gqcIWwaCzV3y3raU1FFiEpCyf3rYPi?usp=sharing).  
Unless you are not using the class provided VESC Tools, Ignore if you get a warning to get the latest VESC version.

**![][image1]**

Connect the LiPO battery alarm to the battery   
Connect the provided RC Car battery to the VESC and a uUSB cable between the VESC and your computer.  
Click on the VESC tools connect icon  
![][image2]  
or   
![][image3]

Note: when you connect the VESC to the VESC Tools below, it may warn you that you have a  
newer version on the VESC.

For VESC 6.x be free to go ahead and upgrade the firmware to the latest. For VESCs V4.x, e.g., V4.2, do not upgrade the firmware. You will use an older version of the VESC tools that has special firmware for VESC 4.x. 

![][image4]  
![][image5]

![][image6]  
![][image7]  
![][image8]  
![][image9]

Yes

DO NOT DISCONNECT THE POWER NOR the UCSD CABLE from the VESC during the firmware update.  
You will most likely damage the VESC if you do.

![][image10]

As of 30Dec22  
The version of firmware we are using is  
6.00  
![][image11]  
VESC Hardware V6.x ex: see this on the VESC Tools when connected ![][image12]  
VESC Edu will see Hw:EDU

Original VESCs 6.x      
Original VESCs Edu  
FLIPSKY \- FSESC 6.6  
FLIPSKY \- FSESC 6.7

Let’s play safe and disconnect the power and uUSB cable from the VESC  
Remove the power from the VESC by disconnecting the battery

Connect the BLDC motor to the VESC  
Connect the motor sensor cables to the VESC  
Connect the servo motor used for steering to the VESC  
Connect the LiPO battery alarm to the battery  
Connect your host computer to the VESC using a USB cable

Connect the battery to the VESC

Start the VESC Tool on your host computer

Using the VESC Tools, connect to the VESC  
![][image13]

You can test the Steering Servo here

![][image14]

![][image15]

### Motor Detection

Once more

Place the robot on the class provided stand. The wheels of the robot should be clear to spin  
Place the robot on the class provided stand. The wheels of the robot should be clear to spin  
Place the robot on the class provided stand. The wheels of the robot should be clear to spin  
Place the robot on the class provided stand. The wheels of the robot should be clear to spin

![][image16]

![][image17]

![][image18]

YES…

![][image19]

![][image20]

\# Medium Inrunner has been working for our robots

\# Note: As a good engineer, check the number of poles you have on your motor ex: 4  
\# Then on the VESC Tools, use that number of poles on your wizard   
\# How, see the part number so some search on the web  
\# Ex: XeRun 3660 G2 sensored motor [https://www.hobbywingdirect.com/products/xerun-3660-g2-sensored-motor](https://www.hobbywingdirect.com/products/xerun-3660-g2-sensored-motor)  
“innovative **4-pole-8-magnet** "staggered pole" rotor (Hobbywing-patented) with low cogging effect and torque pulsation greatly improves control feel around corners.”

![][image21]

How many Cells in your battery?  
3, 4, ?, ??

At UCSD we mostly use 3C for ECE MAE 148 and 4C for DSC178 and our racing robots

![][image22]

\# What else? Number poles? Do some research.

Your robot should spin the wheels forward then a bit backward.  
If it moved backwards than forward, you need to reverser (REV) on the option below)

\<Battery\_TYPE\_LIION…\>

**PLEASE CHECK WHAT KIND OF BATTERY YOU HAVE, GENERALLY:**

3 CELL \- 3AH BATTERIES  
4 CELL \- 4AH BATTERIES

Battery Cells Series  
**\<3\>**

Battery Capacity  
**\<3.000 Ah\>**

![][image23]

\<Next\>  
\<Direct Drive\>

Wheel Diameter   
\<100.00 mm\>

\<Run Detection\>

**Last chance, is your robot over the stand and all the wheels clear to spring?**  
**Are you sure?**  
If yes, proceed, if not then make the wheels clear of any contact.

![][image24]

Write the Motor configuration  
![][image25]

Write the App configuration  
![][image26]

### Sensor Detection

Let’s check what the wizard did for us so we make sure the sensors are being detected on our motors  
![][image27]  
![][image28]  
![][image29]  
![][image30]  
![][image31]  
![][image32]  
Example  
![][image33]

![][image34]

### Enable Servo Control For Steering

Now lets enable to use the VESC PWM (SERVO) cable as output to control a servo motor for steering of our robot

![][image35]  
![][image36]  
Write the App Configuration

### ![][image37]

### As of Fall 2022 we are migrating to the original VESC 6 edu version

So follow VESC6 above.

This is for the previous VESCs older than HW6.x

### VESC Hardware V4.12 **(again if you have V6, follow the instructions above)**

**If you are using a VESC6 compatible device, skip this. VESC6 instructions are above**  
**FLIPSKY \- MINI FSESC4.2** 

 \===========================================  
Note: With the new VESCs 6.x and VESC 6 edu you can skip this. They support the new version of firmware already

We will use a special firmware that allows the VESC to use its PWM connection, normally  
used as input to the VESC as an output to power and control the servo motor we use for  
steering our scale autonomous cars. Unfortunately, the latest versions of VESC Tools are not  
providing the firmware that has the servo out \- vesc\_servoout.bin.  
[Here is where you can get the VESC Tools we will use](https://drive.google.com/drive/folders/1eJoHYFSpNcAuC_M24GmvPr4kfRsdm-JV?usp=sharing). We will use VESC 2.03, which has by  
 default firmware version 4.2.  
\============================================

Pre built VESC Tools  
[https://github.com/rpasichnyk/vesc\_tool/releases](https://github.com/rpasichnyk/vesc_tool/releases)  
[https://github.com/rpasichnyk/vesc\_tool/releases/tag/v2.03](https://github.com/rpasichnyk/vesc_tool/releases/tag/v2.03)

 [\< US$60](https://usa.banggood.com/Flipsky-Mini-FSESC4_20-50A-ESC-Based-Upon-VESC-With-Aluminum-Anodized-Heat-Sink-for-Rc-Car-p-1349277.html?gmcCountry=US&currency=USD&createTmp=1&utm_source=googleshopping&utm_medium=cpc_bgcs&utm_content=frank&utm_campaign=pla-usg-all-pc&gclid=Cj0KCQjwhZr1BRCLARIsALjRVQPrRBs7amfJo5-W6YBpE0tvqMeuQsGOokNCAJ-hOQ4p_G_cjhfIMs8aAldxEALw_wcB&cur_warehouse=CN) VESC (Flipsky Mini). It looks well built. Surprisingly good for the cost. We will see the  
 long term use. You can get the same unit [more expensive](https://flipsky.net/products/mini-fsesc4-20-50a-base-on-vesc-widely-used-in-eskateboard-escooter-ebike) from the manufacturer, go figure.

[https://f1tenth.readthedocs.io/en/latest/getting\_started/driving/drive\_manual.html](https://f1tenth.readthedocs.io/en/latest/getting_started/driving/drive_manual.html)  
I am using the less expensive VESC compatible. I can get them for less than US60 from  
China vs. hundred of dollars of the VESC 6\.

Need to use a firmware version for hardware V4.12    
[https://github.com/RacecarJ/vesc-firmware](https://github.com/RacecarJ/vesc-firmware)    
[https://github.com/RacecarJ/vesc-firmware/tree/master/firm](https://github.com/RacecarJ/vesc-firmware/tree/master/firmware)

At this point I am using the latest VESC Tool V2.03 that supplies the latest firmware V4.2 that  
has the firmware VESC\_servoout.bin. As of 28Apr20, the latest VESC Tool is 2.05.  It has  
firmware 5.1. I don’t see vesc\_servoout.bin there.

I had a copy of VESC Tool V2.03. I uploaded firmware V4.2 VESC\_servoout.bin to the FESC  
4.2 (HW 4.12). The BLDC sensored motor was detected without problems.

Then follow the detection of the motor as in the VESC 6.x

[image1]: (image data omitted)

[image2]: (image data omitted)

[image3]: (image data omitted)

[image4]: (image data omitted)

[image5]: (image data omitted)

[image6]: (image data omitted)

[image7]: (image data omitted)

[image8]: (image data omitted)

[image9]: (image data omitted)

[image10]: (image data omitted)

[image11]: (image data omitted)

[image12]: (image data omitted)

[image13]: (image data omitted)

[image14]: (image data omitted)

[image15]: (image data omitted)

[image16]: (image data omitted)

[image17]: (image data omitted)

[image18]: (image data omitted)

[image19]: (image data omitted)

[image20]: (image data omitted)

[image21]: (image data omitted)

[image22]: (image data omitted)

[image23]: (image data omitted)

[image24]: (image data omitted)

[image25]: (image data omitted)

[image26]: (image data omitted)

[image27]: (image data omitted)

[image28]: (image data omitted)

[image29]: (image data omitted)

[image30]: (image data omitted)

[image31]: (image data omitted)

[image32]: (image data omitted)

[image33]: (image data omitted)

[image34]: (image data omitted)

[image35]: (image data omitted)

[image36]: (image data omitted)

[image37]: (image data omitted)