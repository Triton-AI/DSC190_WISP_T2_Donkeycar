# Setting up RPI

Step 1 install raspberry Pi Imager version (most current/up to date)  
Downloaded from: [https://www.raspberrypi.com/software/](https://www.raspberrypi.com/software/)  
Choose our model (RPI5) or whichever you have 

For this class choose RPI OS (64bit) and make sure you install LEGACY 64 BIT   
You should have a 128gb microuSD card inserted into your computer or USB hub or adapter whichever works best with your computer ![][image1]

Correct OS version to install  
This will have python 3.11   
Will work with DONKEYCAR 5.2.x 

Using the debian trixie will have python 3.13 and will not work and is the source of the camera issues \!\!\!\!\!\!  
![][image2]  
Your host name should be ucsdrobocar-148-TeamNumber   
Ex: ucsdrobocar-148-07   
TA: ucsdrobocar-148-TA  
![][image3]  
this shouldn't matter much but put this if you need too  
![][image4]  
Set username as: pi  
For password choose one that you will remember and share with ONLY your team no one else   
TA password: (distributed by the course staff)  
![][image5]  
Set on home wifi or school   
Ensure your laptop/device is on the network first before you start this entire process 

For school use UCSDRoboCar wifi   
SSID: UCSDRoboCar  
Password: (distributed by the course staff)  
![][image6]  
Enable secure shell   
And select use password authentication 

![][image7]  
This is optional, do it if you want too 

![][image8]

Should look like this   
After you have done these customizations select WRITE  
Once it is finished eject then carefully remove your microuSD if you do not eject you risk ruining the uSD card and corrupting the files/customizations you just flashed onto the RPI 

![][image9]  
After it finishes writing you should see this window click finish  
Then eject your uSD card on your computer FIRST   
Then once it is removed it is safe to be carefully removed from the adapter, computer, or usb hub 

# Powering on RPI

If not done yet by previous teams, install the cooling components. If you touched the RPI components, please clean the surface with alcohol and or alcohol pads.

Raspberry PI 5

**Don’t forget to remove the plastic protection from the thermal pads before installing the cooler. Each thermal pad has a plastic protection that needs to be removed.**

Remove the fan connector cover and then connect the fan cable. Don’t force the connector. There is only one way to get inserted.

Install the RPI into the case  
Install the rubber pads  
Install the RPI using the provided hardware  
Make sure the connectors are aligned with the case   
Insert the cover

Plug in the uSD card of the USB drive into the USB 

The first time you boot your RPI, it will take a few minutes before it loads the OS and does its initial configuration. Be patient.  
You should be able to see the green LED flashing at the RPI as it accesses the drive and may boot a couple of times.  
 

For the initial configuration use the provided USB C 5A power supply connected to the RPI. Basically any 40W or more power PD will work. The RPI may show a warning on the GUI, if you have a monitor connected, about the power not being 5V 5A. Just ignore that. The RPI is looking for a PD signal that not all power supplies can provide. We will change some settings later to allow full power at the USB ports.

Once the RPI boots, you should be able to SSH (secure shell) connect to the RPI using the UCSDRoboCar WiFi.

Ex:  ssh pi@ucsdrobocar-148-05.local 

# Wireless Communication with the RPI

## Adding another WiFi Networks

Ex: your phone as a hot spot

List the available WiFi networks  
sudo nmcli device wifi list

Here are the WiFi access points we use  
   ssid="UCSDRoboCar"  
   password="(distributed by the course staff)"

 sudo nmtui

![][image10]

Or  
![][image11]

\# Then Add Wi-FI connection  
**Note: You can add your phone as an Access Point so you always have a backup connection to your SBC. If you have your phone with you, you can connect to the SBC and then add another WiFi using SSH.**

## Get IP Address of RPI

After connecting to a WiFi Access Point, let's find out the IP address the SBC is getting  
from the network so we can connect to it remotely. 

To get IP address of the SBC  
ifconfig

![][image12]

Lets install a small text editor called nano  
sudo apt-get update  
sudo apt-get install nano  
 

# 

# System Settings

If you need to change the name of the hostname of the SBC. We will configure the name of the SBC based on your Class xxx and Team yy. Hostname ucsdrobocar-xxx-yy where xxx-yy is your class and team number, ex: 148-05, 190-01,190-TA1, 190-TA2  
Example: ucsdrobocar-148-05 for Team 5

You can use sudo raspi-config  
You can change the Hostname and user Password if you want \- please make sure you host name follows the class standard and have a password enabled.  
![][image13]

See current computer information  
hostnamectl  
![][image14]

## 

## Alternatively

## Changing Host name

Replace xxx-yy with class number and team number  
sudo hostnamectl set-hostname ucsdrobocar-xxx-yy

There is one more place to change the hostname  
sudo nano /etc/hosts

![][image15]  
ex: 127.0.1.1       ucsdrobocar-xxx-yy  
Press Ctr-X (^X) to save the file

## Changing Password

If needed, you can change the SBC user password using a Linux command line  
passwd

If not using the electronics speed controller VESC and you are using a I2C PWM board, not the case for ECE MAE 148 (we use VESCs)

sudo raspi-config  
![][image16]  
![][image17]  
![][image18]

Lets reboot the SBC to make sure all settings were saved  
sudo reboot now

## Setting Date and Time

Hint. In the case the clock on the SBC is not updating automatically by getting information   
from the Internet, you need to set the date and time manually or updates and software installs may fail  
Again, if updates are failing, please check and adjust the date/time before asking for help.

Check that the date and time is correct at the SBC and install ntp to auto-update date and time  
date

Manually Setting Date and Time  
sudo date \-s '2019-07-03 09:30:00'

If needed, let's set the time zone. Ex: US/Pacific,  Los Angeles  
sudo dpkg-reconfigure tzdata

If the date and time are not updating automatically after the SBC is connected to the Internet  
These should force a clock synchronization  
sudo apt-get update  
sudo apt-get install ntp  
sudo /etc/init.d/ntp stop  
sudo ntpd \-q \-g  
sudo /etc/init.d/ntp start

Reboot to check if the date / times are updating correctly   
sudo reboot now

if the time is not updating, you can force a time update with  
sudo ntpd \-q \-g

## 

## GUI Settings

If you are running your SBC only using a remote terminal and no graphical user interface, you can disable it to save you some hardware resources. Optional settings when you don’t need the Graphical User Interface on the SBC. Once you have configured your SVC to connect to a WiFi Access Point, there is no need to have the GUI enabled until you need some kind of remote desktop access. Let’s disable it. You can always revert if needed. These steps will save on CPU cycles and save lots of megabytes of RAM.

**Note: when using Intel RealSense cameras, LIDAR, and other ROS sensors, you may need to leave the GUI (X Server running) for troubleshooting.** 

To disable GUI on boot

## ![][image19]

![][image20]

![][image21]

Lets Expand the file system just in case it was not expanded by default  
![][image22]  
![][image23]

sudo apt update  
sudo apt upgrade

You spent several hours on this configuration right?\! Please make a backup of your uSD card \- “[Backup of the uSD Card](https://docs.google.com/document/d/1ZUYJNlxCSAjRByBIBYIxxTeX7HpELBwyW0vGM5CPhpM/edit?usp=sharing)”

end of configuring a RPI

# Optional Configurations

## Enable SSH Connection Without Typing the Password

Generate the Private and Public Keys  
Exchange Security Keys

At the PC  
cd \~  
sudo apt-get install rsync  
ssh-keygen \-t rsa

ubuntu  
cat .ssh/id\_rsa.pub

mac  
cat \~/.ssh/id\_rsa.pub

Copy the output of the command into the buffer (Ctrl-C or Command-C on a Mac)

At the single board computer (SBC) running Linux  
cd \~  
mkdir .ssh  
\> mkdir: cannot create directory ‘.ssh’: File exists  
chmod 700 .ssh  
sudo chown pi:pi .ssh  
nano .ssh/authorized\_keys

# setting up VESC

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

**![][image24]**

Connect the LiPO battery alarm to the battery   
Connect the provided RC Car battery to the VESC and a uUSB cable between the VESC and your computer.  
Click on the VESC tools connect icon  
![][image25]  
or   
![][image26]

Note: when you connect the VESC to the VESC Tools below, it may warn you that you have a  
newer version on the VESC.

For VESC 6.x be free to go ahead and upgrade the firmware to the latest. For VESCs V4.x, e.g., V4.2, do not upgrade the firmware. You will use an older version of the VESC tools that has special firmware for VESC 4.x. 

![][image27]  
![][image28]

![][image29]  
![][image30]  
![][image31]  
![][image32]

Yes

DO NOT DISCONNECT THE POWER NOR the UCSD CABLE from the VESC during the firmware update.  
You will most likely damage the VESC if you do.

![][image33]

As of 30Dec22  
The version of firmware we are using is  
6.00  
![][image34]  
VESC Hardware V6.x ex: see this on the VESC Tools when connected ![][image35]  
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
![][image36]

You can test the Steering Servo here

![][image37]

![][image38]

*\*\***IF YOUR TIRES DO NOT MOVE/STEER that is okay nothing is broken CONTINUE ON TO THE NEXT SECTIONS\*\****

### Motor Detection

Once more

Place the robot on the class provided stand. The wheels of the robot should be clear to spin  
Place the robot on the class provided stand. The wheels of the robot should be clear to spin  
Place the robot on the class provided stand. The wheels of the robot should be clear to spin  
Place the robot on the class provided stand. The wheels of the robot should be clear to spin  
![][image39]  
![][image40]  
**In welcome & wizards click on**   
![][image41]

![][image42]

YES…

![][image43]

![][image44]

\# Medium Inrunner has been working for our robots

\# Note: As a good engineer, check the number of poles you have on your motor ex: 4  
\# Then on the VESC Tools, use that number of poles on your wizard   
\# How, see the part number so some search on the web  
\# Ex: XeRun 3660 G2 sensored motor [https://www.hobbywingdirect.com/products/xerun-3660-g2-sensored-motor](https://www.hobbywingdirect.com/products/xerun-3660-g2-sensored-motor)  
“innovative **4-pole-8-magnet** "staggered pole" rotor (Hobbywing-patented) with low cogging effect and torque pulsation greatly improves control feel around corners.”

![][image45]  
How many Cells in your battery? (for 148 choose 4\)   
3, 4, ?, ??

At UCSD we mostly use 3C for ECE MAE 148 and 4C for DSC178 and our racing robots

![][image46]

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

![][image47]

\<Next\>  
\<Direct Drive\>

**Wheel Diameter**   
**\<100.00 mm\>**

\<Run Detection\>

**Last chance, is your robot over the stand and all the wheels clear to spring?**  
**Are you sure?**  
If yes, proceed, if not then make the wheels clear of any contact.

![][image48]

Write the Motor configuration  
![][image49]

Write the App configuration  
![][image50]

### Sensor Detection

Let’s check what the wizard did for us so we make sure the sensors are being detected on our motors  
![][image51]  
![][image52]  
![][image53]  
![][image54]  
![][image55]  
![][image56]

![][image57]  
Run the detection for the hall sensors then apply it 

This is an example of what your values should look like after starting hall sensor detection not what you should manually enter  
![][image58]

![][image59]

### Enable Servo Control For Steering

Now lets enable to use the VESC PWM (SERVO) cable as output to control a servo motor for steering of our robot

![][image60]  
![][image61]  
Write the App Configuration

### ![][image62]

**Now attempt to steer your servo motor once again \!\!\!\!**  
**It should be moving the front wheels left/right if not come see a TA** 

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

# EBU2 laps now on github

# DonkeyCar Setup: Installation, Configuration, & Training

### 1\. Raspberry Pi System Prep

Goal: Prepare the Raspberry Pi operating system to handle high-performance tasks and utilize all available storage.  
Step 1: Update the System Ensure your Pi has the latest security patches and software lists.  
\- sudo apt-get update \--allow-releaseinfo-change  
\- sudo apt-get upgrade  
Step 2: Configure Hardware Settings We need to enable specific hardware interfaces and ensure the Pi uses the full capacity of your SD card.  
\- sudo raspi-config

* Actions inside the menu:  
  1. Interfacing Options: Enable I2C.  
  2. Advanced Options: Select Expand Filesystem.  
  3. Finish: Exit and select "Yes" to reboot .

### 2\. DonkeyCar Installation

Goal: Create a dedicated Python environment for DonkeyCar to prevent conflicts with other projects.  
Step 1: Create Virtual Environment  
\# Create the environment named 'env'  
\- python3 \-m venv env \--system-site-packages

\# Add the activation command to your startup script so it runs automatically  
\- echo "source \~/env/bin/activate" \>\> \~/.bashrc  
\- source \~/.bashrc

* Why? This keeps your DonkeyCar libraries separate from the system libraries .

Step 2: Install Dependencies Install the heavy-duty math and file-handling libraries required by the AI.  
\- sudo apt install libcap-dev libhdf5-dev libhdf5-serial-dev  
Step 3: Install DonkeyCar Software  
\- pip install donkeycar\[pi\]

* Alternative (only if you need a specific custom version): Clone from GitHub and install manually.

\- mkdir projects  
\- cd projects  
\- git clone https://github.com/autorope/donkeycar  
\- cd donkeycar  
\- git checkout \<Version you want\>   
\- pip install \-e .\[pi\]

Step 4: Create Your Car Directory This folder will hold your configuration, data (tubs), and models.

* Command: donkey createcar \--path \~/mycar

---

### 3\. Component Verification

Goal: Ensure the camera (Oak-D Lite), Motor Controller (VESC), and Joystick are recognized by the Pi before we try to drive.

#### A. Camera Setup (Oak-D Lite)

1\. Install Drivers:

- pip install depthai==2.21.2.0  
* Verify: Run lsusb. You should see "Intel Movidius MyriadX" listed .

2\. Configure Permissions (USB Rules): We need to give non-root users permission to access the camera hardware.  
\- sudo curl \-L https://raw.githubusercontent.com/luxonis/depthai-python/main/resources/udev/80-movidius.rules \-o /etc/udev/rules.d/80-movidius.rules  
\- sudo udevadm control \--reload-rules  
\- sudo udevadm trigger  
\- sudo usermod \-aG plugdev $USER  
\- sudo usermod \-aG dialout $USER  
\- sudo reboot  
\- sudo tee /etc/udev/rules.d/80-movidius.rules \> /dev/null \<\<'EOF'  
\\\# Intel Movidius / Luxonis OAK (MyriadX) \- allow non-root access  
SUBSYSTEM=="usb", ATTR{idVendor}=="03e7", MODE:="0666"  
EOF  
\- sudo udevadm control \--reload-rules  
\- sudo udevadm trigger  
\- source \~/env/bin/activate  
\- python3 \- \<\< 'EOF'  
import depthai as dai  
print("DepthAI:", dai.\_\_version\_\_)  
print("Devices:", dai.Device.getAllAvailableDevices())  
EOF

* Why? Without this, the camera will fail to open because the user "pi" won't have permission to "talk" to the USB device .

3\. Test the Camera: Run this Python script to confirm the camera is alive.  
\- python3 \- \<\< 'EOF'  
import depthai as dai  
print("Available devices:", dai.Device.getAllAvailableDevices())  
with dai.Device() as device:  
    print("Opened device:", device.getDeviceName())  
    print("MXID:", device.getMxId())  
    print("USB speed:", device.getUsbSpeed())  
EOF

* Success Output: Opened device: OAK-D-LITE-FF .

#### B. Motor Controller (VESC)

1\. Check Connection:  
\- ls /dev/ttyACM\*

* Expected: /dev/ttyACM0 (or ACM1) .

2\. Install VESC Library:  
\- pip install git+[https://github.com/LiamBindle/PyVESC.git@master](https://github.com/LiamBindle/PyVESC.git@master)  
\- ls \-l /etc/udev/rules.d/80-movidius.rules  
\- wc \-c /etc/udev/rules.d/80-movidius.rules  
\- cat /etc/udev/rules.d/80-movidius.rules

#### C. Joystick (Logitech F710)

1\. Install Tools:

- sudo apt install \-y joystick evtest

2\. Identify the Controller:

- sudo evtest  
* Action: Select the Event ID for "Sony Computer Entertainment" or "Logitech Gamepad" (e.g., Event 5). Move the sticks to verify input .

3/ Checking permissions: 

- python3 \- \<\< 'EOF'

import os  
print(os.path.exists("/dev/input/js0"))  
EOF  
Expected Output:   
True

#### C. TensorFlow Verification

- python3 \- \<\< 'EOF'

import tensorflow as tf  
print("TensorFlow version:", tf.\_\_version\_\_)  
EOF

Expected Output:   
TensorFlow version: 2.15.1

- python3 \- \<\< 'EOF'

import tensorflow as tf  
a \= tf.constant(\[\[1.0, 2.0\],\[3.0, 4.0\]\])  
b \= tf.constant(\[\[5.0, 6.0\],\[7.0, 8.0\]\])  
c \= tf.matmul(a, b)  
print("matmul result:\\n", c.numpy())  
EOF

Expected output:   
matmul result:  
 \[\[19. 22.\]  
 \[43. 50.\]\]

- python3 \- \<\< 'EOF'

import tensorflow as tf  
print("TF version:", tf.\_\_version\_\_)  
print("Built with CUDA:", tf.test.is\_built\_with\_cuda())  
print("Physical devices:", tf.config.list\_physical\_devices())  
EOF

Expected output:   
TF version: 2.15.1  
Built with CUDA: False  
Physical devices: \[PhysicalDevice(name='/physical\_device:CPU:0', device\_type='CPU')\]

### 4\. Code & Config Modifications

Goal: Patch specific files to make the DonkeyCar code compatible with our specific hardware (VESC and Oak-D).

#### Step 1: Patch VESC.py

* File: nano /home/pi/env/lib/python3.11/site-packages/pyvesc/VESC/VESC.py  
* Action: Find the firmware check block. Replace the standard version check with a "catch-all" to prevent crashes on newer firmware.

Find this line:   
        **\# check firmware version and set GetValue fields to old values if pre version 3.xx**  
        version \= self.get\_firmware\_version()  
Comment out:  
**\#        if int(version.split('.')\[0\]) \< 3:**  
**\#            GetValues.fields \= pre\_v3\_33\_fields**  
Add this below the commented out lines:   
        **if** **not** version **or** str(version).lower() \== **"none"**:  
            version \= **"3.0"**  
        **if** int(str(version).split(**'.'**)\[0\]) \<3:  
            GetValues.fields \= pre\_v3\_33\_fields

Test:

- python \-c "import pyvesc; import serial; print('pyvesc OK, pyserial', serial.\_\_version\_\_)"

Output:   
pyvesc OK, pyserial 3.5

Step 2: Patch tub\_v2.py

* File: nano /home/pi/env/lib/python3.11/site-packages/donkeycar/parts/tub\_v2.py  
* Action: Ensure image file naming includes self.manifest.current\_index to prevent data overwrites .

Find Line: 

- name \= Tub.\_image\_file\_name(self.manifest.current\_index, key, ext=**'.png'**)

Change to this: 

- name \= Tub.\_image\_file\_name(self.manifest.current\_index, key, extension=**'.png'**)

#### Step 3: Patch oak\_d.py

* File: nano /home/pi/env/lib/python3.11/site-packages/donkeycar/parts/oak\_d.py  
* Action: Separate the rgb and depth queues.  
  * Why? The default code tries to pull both queues at once. We want to check if self.enable\_rgb: and if self.enable\_depth: separately to avoid errors if one is disabled .

Find Lines & Comment them out:   
**\#        if self.enable\_rgb or self.enable\_depth:**  
**\#**  
**\#            self.depth\_queue: DataOutputQueue \= self.oak\_d\_device.getOutputQueue(**  
**\#**                **name="depth", maxSize=1, blocking=False**  
**\#            )**  
**\#            self.rgb\_queue: DataOutputQueue \= self.oak\_d\_device.getOutputQueue(**  
**\#**                **"rgb", maxSize=1, blocking=False**  
**\#            )**  
**\#**  
**\#            depth\_frame \= self.get\_frame(self.depth\_queue)**  
**\#            rgb\_frame \= self.get\_frame(self.rgb\_queue)**  
**\#**  
**\#            self.depth\_image \= depth\_frame**  
**\#            self.color\_image \= rgb\_frame**  
Add these lines below commented section:   
        **if** self.enable\_rgb:  
            self.rgb\_queue: DataOutputQueue \= self.oak\_d\_device.getOutputQueue(  
                **"rgb"**, maxSize=1, blocking=**False**  
            )  
            rgb\_frame \= self.get\_frame(self.rgb\_queue)  
            self.color\_image \= rgb\_frame  
        **else**:  
            self.color\_image \= **None**  
        **if** self.enable\_depth:  
            self.depth\_queue: DataOutputQueue \= self.oak\_d\_device.getOutputQueue(  
                name=**"depth"**, maxSize=1, blocking=**False**  
            )  
            depth\_frame \= self.get\_frame(self.depth\_queue)  
            self.depth\_image \= depth\_frame  
        **else**:  
            self.depth\_image \= **None**

#### Step 4: Update myconfig.py

* File: nano \~/mycar/myconfig.py  
* Action: Update the following key parameters to match your hardware:  
  * Camera: CAMERA\_TYPE \= "OAKD", IMAGE\_W \= 160, IMAGE\_H \= 120\.  
  * Drivetrain: DRIVE\_TRAIN\_TYPE \= "VESC", VESC\_SERIAL\_PORT \= "/dev/ttyACM0".  
  * Joystick: CONTROLLER\_TYPE \= 'ps4' (or your specific model), USE\_JOYSTICK\_AS\_DEFAULT \= True.  
  * Recording: AUTO\_RECORD\_ON\_THROTTLE \= True.  
  * Steering: VESC\_STEERING\_SCALE \= 0.5 (prevents over-steering).  
  * Refer below for the full configuration list .

TRANSFORMATIONS \= \[**'RESIZE'**\]  
RESIZE\_WIDTH \= 160  
RESIZE\_HEIGHT \= 120  
DRIVE\_LOOP\_HZ \= 20      **\# the vehicle loop will pause if faster than this speed.**  
MAX\_LOOPS \= **None**        **\# the vehicle loop can abort after this many iterations, when given a positive integer.**  
**\#**   
**\# \#CAMERA**  
CAMERA\_TYPE \= **"OAKD"**   **\# (PICAM|WEBCAM|CVCAM|CSIC|V4L|D435|OAKD|MOCK|IMAGE\_LIST)**  
IMAGE\_W \= 160  
IMAGE\_H \= 120  
IMAGE\_DEPTH \= 3         **\# default RGB=3, make 1 for mono**  
CAMERA\_FRAMERATE \= DRIVE\_LOOP\_HZ  
CAMERA\_VFLIP \= **False**  
CAMERA\_HFLIP \= **False**  
CAMERA\_INDEX \= 0   
DRIVE\_TRAIN\_TYPE \= **"VESC"**  
VESC\_MAX\_SPEED\_PERCENT \=.5  **\# Max speed as a percent of the actual speed**  
VESC\_SERIAL\_PORT= **"/dev/ttyACM0" \# Serial device to use for communication. Can check with ls /dev/tty\***  
VESC\_HAS\_SENSOR= **True \# Whether or not the bldc motor is using a hall effect sensor**  
VESC\_START\_HEARTBEAT= **True \# Whether or not to automatically start the heartbeat thread that will keep commands alive.**  
VESC\_BAUDRATE= 115200 **\# baudrate for the serial communication. Shouldn't need to change this.**  
VESC\_TIMEOUT= 0.05 **\# timeout for the serial communication**  
VESC\_STEERING\_SCALE= 0.5 **\# VESC accepts steering inputs from 0 to 1\. Joystick is usually \-1 to 1\. This changes it to \-0.5 to 0.5**  
VESC\_STEERING\_OFFSET \= 0.5 **\# VESC accepts steering inputs from 0 to 1\. Coupled with above change we move Joystick to 0 to 1**  
USE\_JOYSTICK\_AS\_DEFAULT \= **True**      **\#when starting the manage.py, when True, will not require a \--js option to use the joystick**  
JOYSTICK\_MAX\_THROTTLE \= 0.5         **\#this scalar is multiplied with the \-1 to 1 throttle value to limit the maximum throttle. This can help if you drop the controller or just d**\>  
JOYSTICK\_STEERING\_SCALE \= 1.0       **\#some people want a steering that is less sensitve. This scalar is multiplied with the steering \-1 to 1\. It can be negative to reverse dir.**  
AUTO\_RECORD\_ON\_THROTTLE \= **True**      **\#if true, we will record whenever throttle is not zero. if false, you must manually toggle recording with some other trigger. Usually circle**\>  
CONTROLLER\_TYPE \= **'ps4'**            **\#(ps3|ps4|xbox|pigpio\_rc|nimbus|wiiu|F710|rc3|MM1|custom) custom will run the my\_joystick.py controller written by the \`donkey createjs\` comm**\>  
USE\_NETWORKED\_JS \= **False**            **\#should we listen for remote joystick control over the network?**  
NETWORK\_JS\_SERVER\_IP \= **None**         **\#when listening for network joystick control, which ip is serving this information**  
JOYSTICK\_DEADZONE \= 0.01            **\# when non zero, this is the smallest throttle before recording triggered.**  
JOYSTICK\_THROTTLE\_DIR \= \-1.0         **\# use \-1.0 to flip forward/backward, use 1.0 to use joystick's natural forward/backward**  
USE\_FPV \= **False**                     **\# send camera data to FPV webserver**  
JOYSTICK\_DEVICE\_FILE \= **"/dev/input/js0" \# this is the unix file use to access the joystick.**  
OAKD\_RGB \= **True**       **\# True to capture RGB image**  
OAKD\_DEPTH \= **False**     **\# True to capture depth as image array**  
OAKD\_ID \= **None**        **\# serial number of camera or None if you only have one camera (it will autodetect)**

### 5\. Driving & Data Collection

Goal: Collect training data by manually driving the car.  
1\. Launch the Car:  
\- python manage.py drive

* Web Interface: Access http://\<your\_hostname\>.local:8887 to see the camera feed.

2\. Collect Data (The EBU2 Courtyard):

* Laps: Drive 20-25 smooth laps.  
* Technique: Stay in the middle of the lane. Avoid jerky movements.  
* Lighting: Drive when the sun is consistent. Shadows or sudden brightness changes can confuse the model.  
* Storage: Data is saved to data/tub\_x\_xx\_xx.

### 6\. Training the Model

Goal: Teach the AI to drive based on the data you collected.  
Command Options:  
Train on ONE specific tub:  
\- python train.py \--tub data/tub\_1\_26\_26 \--model models/\<NameOfYourModel\>.h5  
Train on ALL data (Recommended):

\- python train.py \--tub data \--model models/\<NameOfYourModel\>.h5

Why? More data generally equals a better driver .

### 7\. Autonomous Driving

Goal: Let the AI take the wheel.  
1\. Launch with Model:  
\- python manage.py drive \--model models/\<NameOfYourModel\>.h5  
2\. Engage Autopilot:

* Controller: Press the assigned "Mode" button (often "Start" or a shoulder button) to toggle Local Pilot.  
* Web UI: Select Full Auto from the dropdown menu.  
* Safety Warning: Be ready to take over\! Start at a lower speed (VESC\_MAX\_SPEED) until you trust the model .

# GPS Laps now on github

# GPS Laps Documentation: PointOneNav & DonkeyCar Setup

### 1\. Hardware Setup & Location

Goal: Establish a strong connection for the GPS and WiFi extender to ensure high-precision positioning.  
Location: The testing area is near Fallen Star (the crooked house) and Warren Mall. 

Equipment Setup:

1. WiFi Extender: Place the white antenna on the tripod.  
   * Action: Ensure the "circled object" (the face of the antenna) is pointing toward EBU2 (the engineering building) to catch the university WiFi signal.  
   * Power: Use the provided portable battery (ALLWEI) to power the antenna. Do not use this battery to charge other devices; it is dedicated to the antenna.

![][image63]  
![][image64]  
![][image65] 

2. GPS Unit (PointOneNav):  
   * This unit does not require initial manual configuration; it streams data immediately upon power-up.

![][image66]

### 2\. Software Prerequisites (Terminal 1\)

Goal: Install the necessary drivers and Python environments to talk to the GPS unit.  
Note: The GPS system requires two separate terminal windows running simultaneously. We will call this Terminal 1\.  
Step 1: User Permissions We need to ensure your user account has permission to access USB devices (like the GPS).  
\- sudo adduser pi dialout  
\- sudo reboot now

* (If you are already in the group, you can skip the reboot, but it's safer to do it) .

Step 2: Install Environment Manager (Miniforge) We use Miniforge to manage Python dependencies cleanly without breaking the system Python.  
\- git clone https://github.com/UCSD-ECEMAE-148/quectel  
\- cd quectel/p1\_runner  
\- wget "https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-$(uname)-$(uname \-m).sh"  
\- bash Miniforge3-Linux-aarch64.sh  
\- sudo reboot now

* Why? This installs conda/mamba, which allows us to create a specific "sandbox" (environment) for the GPS software .

Step 3: Create Python Environment SSH back into the Pi and create an environment named py37.  
\- mamba create \-n py37 \-c conda-forge python=3.7 pip  
\- mamba activate py37  
\- pip install pyserial fusion\_engine\_client pynmea ntripstreams websockets

* Why? The GPS drivers require specific versions of Python and libraries. This ensures they don't conflict with DonkeyCar .

Step 4: Configure the GPS Module We need to tell the GPS hardware to output the correct data format (NMEA GGA) at a specific rate so the robot can read it.  
\# Exit the environment briefly to ensure clean slate  
conda deactivate

- Again until you just see your name no (base) and no (py37) or (env)

\# Re-activate  
source \~/env/bin/activate

- Should see (env)

cd \~/quectel/p1\_runner

\# Install setup tools  
python \-m pip install \-U pip setuptools wheel  
python \-m pip install \-r requirements.txt  
pip install pyserial fusion\_engine\_client pynmea ntripstreams websockets

\# Reset and Configure GPS  
python3 bin/config\_tool.py reset factory  
python3 bin/config\_tool.py apply uart2\_message\_rate nmea gga on  
python3 bin/config\_tool.py save

* Why? reset factory clears old junk settings. uart2\_message\_rate tells the GPS to send location data over the USB wire. save makes these settings permanent .

\# Exit the environment briefly to ensure clean slate  
deactivate   
\# Re-activate you should see (env)(py37) after running the commands below  
conda activate py37  
source \~/env/bin/activate

### 3\. Running the GPS Corrections (Terminal 1\)

Goal: Connect to the "Polaris" network to get RTK (Real-Time Kinematic) corrections. This turns standard GPS (meters of error) into high-precision GPS (centimeters of error).  
Step 1: Launch the Runner You need a specific Device ID and Polaris Password. (See the list below or provided in class).  
Command (in Terminal 1, inside py37 env):  
Bash  
python3 bin/runner.py \--device-id \<YOUR\_POLARIS\_USERNAME\> \--polaris \<YOUR\_POLARIS\_PASSWORD\> \--device-port /dev/ttyUSB1

* (Note: Try /dev/ttyUSB0 if USB1 fails) .

Step 2: Verify Output You should see logs indicating "Device reset complete. Starting data logging."

* If you are inside, you will see \[LLA=nan, nan, nan\] (No signal).  
* Action: Step outside. You should see valid coordinate numbers appearing.

Polaris RTK credentials are distributed by the course staff and are not reproduced here.

**IMPORTANT: Leave this terminal running\! Do not close it.**

### 4\. DonkeyCar Setup (Terminal 2\)

Goal: Configure the DonkeyCar software to listen to the GPS data running in Terminal 1\.  
Step 1: Create the Car Folder Open a NEW terminal (Terminal 2).  
Commands:  
Bash  
\# Ensure you are in the donkeycar environment, NOT py37  
conda deactivate

- Again until you just see your name no (base) and no (py37) or (env)

source \~/env/bin/activate  
\# Create the car directory  
donkey createcar \--template-path follow-path \--path \~/gpscar

* Why? We use the follow-path template specifically for GPS waypoint navigation.

Step 2: Edit myconfig.py We must edit the configuration file to enable GPS and VESC (motor controller) support.

* Command: nano \~/gpscar/myconfig.py

Add/Uncomment the following settings:  
A. GPS Settings  
GPS\_SERIAL \= "/dev/ttyUSB0"      \#(USB1 if USB0 used above or USB2 if USB1 used above) \#pointone nav  
\#This is referring to the following line: python3 bin/runner.py \--device-id \#\<polaris\_username\> \--polaris \<polaris\_password\> \--device-port /dev/ttyUSB1   
\#GPS\_SERIAL \= “/dev/ttyUSB0” \#ublox, note that port may change to USB1 as lidar and \#GPS both use /dev/ttyUSBn  
GPS\_SERIAL\_BAUDRATE \= 460800     \# Required for PointOne Nav  
GPS\_DEBUG \= True  
HAVE\_GPS \= True  
GPS\_NMEA\_PATH \= None

B. VESC (Motor) Settings  
DRIVE\_TRAIN\_TYPE \= "VESC"  
VESC\_MAX\_SPEED\_PERCENT \= 0.5     \# Limits speed to 50% for safety  
VESC\_SERIAL\_PORT \= "/dev/ttyACM0"  
VESC\_BAUDRATE \= 115200  
VESC\_STEERING\_SCALE \= 0.5        \# Scales inputs (usually 0 to 1\)  
VESC\_STEERING\_OFFSET \= 0.5

C. Joystick/Controller Settings  
USE\_JOYSTICK\_AS\_DEFAULT \= True  
JOYSTICK\_MAX\_THROTTLE \= 0.5  
CONTROLLER\_TYPE \= 'ps4'          \# Or 'xbox' / 'custom' / ‘F710’  
JOYSTICK\_DEVICE\_FILE \= "/dev/input/js0"

D. Button Mappings (Crucial) Map these buttons to your controller so you can record and play without a keyboard.  
SAVE\_PATH\_BTN \= "R1"             \# Saves the recorded path to file  
RESET\_ORIGIN\_BTN \= "B"           \# Resets (0,0) to current location  
ERASE\_PATH\_BTN \= "Y"             \# Clears memory  
TOGGLE\_RECORDING\_BTN \= "L1"      \# Starts/Stops recording waypoints

E. Set camera to mock since it is not needed we are only using gps for these laps  
CAMERA\_TYPE \= "MOCK"

### 

### 5\. Driving & Recording a Path

Goal: Manually drive the car to "teach" it the track.  
Step 1: Launch In Terminal 2:  
cd \~/gpscar  
python manage.py drive

Step 2: Recording Procedure

1. Start: Drive the car to your desired starting line.  
2. Reset: Press the ERASE\_PATH\_BTN ("Y") or RESET\_ORIGIN\_BTN ("B").  
   * Why? This sets your current location as (0,0) relative to the map.  
3. Record: Press TOGGLE\_RECORDING\_BTN ("L1").  
4. Drive: Drive the car manually around the loop. Try to drive smoothly.  
5. Finish: Stop exactly where you started (to close the loop).  
6. Stop Record: Press TOGGLE\_RECORDING\_BTN ("L1") again.  
7. Save: Press SAVE\_PATH\_BTN ("R1").  
   * Note: This saves the path to a CSV file defined in your config.

\#The logitech buttons are named stuff like “X” or “R1” See the example config below.  
SAVE\_PATH\_BTN \= "R1"    	\# button to save path  
LOAD\_PATH\_BTN \= "X"         	\# button (re)load path  
RESET\_ORIGIN\_BTN \= "B" 	\# button to press to move car back to origin  
ERASE\_PATH\_BTN \= "Y" 	\# button to erase path  
TOGGLE\_RECORDING\_BTN \= "L1" \# button to toggle recording mode  
INC\_PID\_D\_BTN \= None        	\# button to change PID 'D' constant by PID\_D\_DELTA  
DEC\_PID\_D\_BTN \= None        	\# button to change PID 'D' constant by \-PID\_D\_DELTA  
INC\_PID\_P\_BTN \= "None"        	\# button to change PID 'P' constant by PID\_P\_DELTA  
DEC\_PID\_P\_BTN \= "None"        	\# button to change PID 'P' constant by \-PID\_P\_DELTA

### 6\. Autonomous Playback (Path Following)

Goal: Have the car drive itself using the recorded path.

1. Position: Place the car at the exact start point used during recording.  
2. Reset: Press RESET\_ORIGIN\_BTN ("B").  
   * Why? The car needs to know that "here" is the start of the map.  
3. Load: Press LOAD\_PATH\_BTN (configured in config, often linked to Start/Select or auto-loaded).  
4. Engage: Switch your controller to Autopilot (usually the "Start" button or Mode button depending on controller setup).  
   * Result: The car should steer and throttle itself.

### 

### 7\. PID Tuning Guide

Goal: If the car wobbles or cuts corners, you need to tune the PID (Proportional, Integral, Derivative) values in myconfig.py.  
The Coefficients:

* P (Proportional): The immediate correction.  
  * Too Low: Car turns too slowly for corners (understeer).  
  * Too High: Car oscillates wildly (wobbles) or spins in circles .  
* D (Derivative): Dampens the motion.  
  * Role: Reduces the "weaving" caused by a high P value. It anticipates the movement.  
* I (Integral): Accumulates error over time.  
  * Role: Fixes long-term drift (e.g., if one wheel is smaller). Usually left at 0 for this application.

Tuning Strategy:

1. Set D and I to 0\. Start with only P.  
2. Find P: Increase P until the car follows the line but oscillates (weaves back and forth) around it.  
3. Find D: Increase D to smooth out those oscillations. D forces the car to "get back on the path" faster and reduces overshoot.  
   * Tip: D is often set higher than P in these applications.  
4. Test: Start slow. Once stable, increase VESC\_MAX\_SPEED\_PERCENT and re-tune if necessary.

# ros now on github

# UCSD Robocar Framework: Complete Setup & Calibration Guide

### 1\. Initial Setup & Docker Installation

Goal: Prepare your Raspberry Pi by installing Docker, which allows us to run the Robocar software in a self-contained environment (container) without messing up the main operating system.  
Step 1: SSH into your Pi Access your robot's terminal remotely.  
\- ssh pi@ucsdrobocar-148-TA.local (Replace with your specific hostname).  
Step 2: Clean Up Old Installations Before installing, we remove any conflicting old versions of Docker to prevent errors.  
\- sudo apt remove docker docker-engine docker.io containerd runc

* (Note: If it says "package not found," that’s okay\! It just means your system was already clean.)

Step 3: Install Prerequisites We need special tools (like curl and gnupg) to download and verify the Docker security keys.  
\- sudo apt update  
\- sudo apt install ca-certificates curl gnupg \-y  
\- sudo install \-m 0755 \-d /etc/apt/keyrings  
Step 4: Add Docker's Official Repository We tell the Pi exactly where to download the official, secure version of Docker.  
\- curl \-fsSL https://download.docker.com/linux/debian/gpg | sudo gpg \--dearmor \-o /etc/apt/keyrings/docker.gpg  
\- sudo chmod a+r /etc/apt/keyrings/docker.gpg  
\- echo "deb \[arch=$(dpkg \--print-architecture) signed-by=/etc/apt/keyrings/docker.gpg\] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION\_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list \> /dev/null  
Step 5: Install Docker Engine Now that the repository is set up, we install the actual Docker software.  
\- sudo apt update  
\- sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin \-y  
Step 6: User Permissions By default, only "root" can run Docker. We add your user ($USER) to the docker group so you don't have to type sudo every time.  
\- sudo usermod \-aG docker $USER  
\- sudo reboot

* (The reboot is required for permission changes to take effect.)

Step 7: Verification Once the Pi reboots, SSH back in and verify Docker is working.  
Commands:  
\- docker \--version  
\- docker run hello-world

* Success: You should see a message saying "Hello from Docker\!"

### 2\. Pulling the Robocar Image

Goal: Download the pre-built UCSD Robocar software environment. This contains all the ROS2 code, drivers, and tools you need.

* Network Warning: This download is large (\~14.7GB). If the school WiFi freezes, try using a home network.

\- docker pull djnighti/ucsd\_robocar:devel

* Expect this to take 20-30 minutes.

Verification: Check that the image exists on your Pi.  
\- docker images | grep ucsd\_robocar

* Expected Output: djnighti/ucsd\_robocar:devel

### 3\. Graphical Interface Setup (X11 Forwarding)

Goal: The robot needs to send visual windows (like camera feeds and calibration tools) back to your laptop screen.  
Step 1: Install X11 Apps on Pi  
\- sudo apt update  
\- sudo apt install \-y x11-apps  
Step 2: Install X11 on Your Laptop

* Mac: Install XQuartz from the App Store/website.  
* Windows: Install MobaXterm (it handles X11 forwarding automatically).

Step 3: Connect with Forwarding When you SSH into the Pi, you must add the \-X flag to enable window forwarding.  
\- ssh \-X [pi@ucsdrobocar-148-TA.local](mailto:pi@ucsdrobocar-148-TA.local) or alternatively ssh \-Y [pi@ucsdrobocar-148-TA.local](mailto:pi@ucsdrobocar-148-TA.local)

* Test: Run xeyes. If a pair of eyes appears on your laptop screen that follows your mouse, it works\!

![][image67]

### 4\. Running the Docker Container

Goal: Start the software environment. We use a helper function in .bashrc to make the launch command easier.  
Step 1: Setup Shortcut Open your configuration file: nano \~/.bashrc Paste the robocar\_docker function provided in the source documentation to the bottom of the file. This function handles all the complex "volumes" and "device" mapping automatically.  
{  
    docker run \\  
    **\--name** **TA\_TEST\_CONTAINER** \\  
    \-it \\  
    **\--privileged** \\  
    **\--net**\=host \\  
    **\-e** DISPLAY\=**$DISPLAY** \\  
    **\--volume** /dev/bus/usb:/dev/bus/usb \\  
    **\--device-cgroup-rule**\=**'c 189:\* rmw'** \\  
    **\--device** /dev/video0 \\  
    **\--volume**\=**"$HOME/.Xauthority:/root/.Xauthority:rw"** \\  
    **\--volume** /etc/passwd:/etc/passwd:ro \\  
    **\--volume** /etc/group:/etc/group:ro \\  
    djnighti/ucsd\_robocar:**${2:-devel}**  
}  
**Replace TA\_TEST\_CONTAINER with your desired name\!**   
Step 2: Reload and Run

* Command: source \~/.bashrc  
* Launch: robocar\_docker TA\_TEST\_CONTAINER (Replace TA\_TEST\_CONTAINER with your desired name)	  
  * This will only make the docker if you exit then you will need to start the docker again   
    * docker start \<DOCKER\_NAME\>  
  * After you start it you enter it by doing:   
    * docker exec \-it \<DOCKER\_NAME\> bash

Step 3: Multi-Terminal Access You will often need multiple terminal windows (one for launching, one for editing config, one for debugging).

* New Terminal Command: docker exec \-it TA\_TEST\_CONTAINER bash

### 5\. Fixing Python Errors (If Needed)

Goal: Occasionally, the container may throw a python attribute error regarding apport\_python\_hook.

* Solution: Create a "safe" sitecustomize.py file that ignores this specific error.  
* Action: Copy and paste the script block from Source \[500-509\] into your terminal. This creates a file that catches the exception and allows the code to proceed safely.

\- cat \> /usr/lib/python3.8/sitecustomize.py \<\<'EOF'  
\# Safe sitecustomize for containers:  
\# Only install apport hook if available and compatible.  
try:  
    import apport\_python\_hook  
    if hasattr(apport\_python\_hook, "install"):  
        apport\_python\_hook.install()  
except Exception:  
    pass  
EOF

\- rm \-f /usr/lib/python3.8/\_\_pycache\_\_/sitecustomize.cpython-38.pyc 2\>/dev/null || true  
\- python3 \-c "print('python clean')"  
\- ros2 \--help | head

\- cd /home/projects/ros2\_ws/src/ucsd\_robocar\_hub2/ucsd\_robocar\_nav2\_pkg  
\- sed \-n '1,160p' package.xml  
\- sed \-n '1,200p' setup.py  
\- ls \-la  
\- cd /home/projects/ros2\_ws/src/ucsd\_robocar\_hub2/ucsd\_robocar\_nav2\_pkg

### 6\. Package Installation & Build

Goal: Setup the ucsd\_robocar\_nav2\_pkg which handles the navigation logic.  
Step 1: Update setup.py Navigate to the package directory and update the setup.py file to ensure all launch and config files are correctly installed.

* Action: Copy the setup.py content from Source \[524-556\] into your file. This tells ROS2 explicitly where to find your launch files, config files, and rviz setups.

\- cat \> setup.py \<\<'EOF'  
from setuptools import setup  
import os

package\_name \= 'ucsd\_robocar\_nav2\_pkg'  
def package\_files(directory):  
    paths \= \[\]  
    for (path, \_, filenames) in os.walk(directory):  
        for f in filenames:  
            paths.append(os.path.join(path, f))  
    return paths  
data\_files \= \[  
    ('share/ament\_index/resource\_index/packages', \['resource/' \+ package\_name\]),  
    ('share/' \+ package\_name, \['package.xml'\]),  
\]  
\# Install non-Python ROS assets  
for d in \['launch', 'config', 'rviz', 'urdf', 'ros\_data'\]:  
    if os.path.isdir(d):  
        data\_files.append((os.path.join('share', package\_name, d), package\_files(d)))  
setup(  
    name=package\_name,  
    version='0.0.0',  
    packages=\[package\_name\],  
    data\_files=data\_files,  
    install\_requires=\['setuptools'\],  
    zip\_safe=True,  
    maintainer='root',  
    maintainer\_email='[root@todo.todo](mailto:root@todo.todo)',  
    description='Nav2 launch/config package for UCSD RoboCar',  
    license='TODO',  
    tests\_require=\['pytest'\],  
    entry\_points={'console\_scripts': \[\]},  
)  
EOF

\- ls \-l resource/ucsd\_robocar\_nav2\_pkg

\- ls \-la ucsd\_robocar\_nav2\_pkg

Step 2: Build the Workspace Before running anything, we must compile the code.  
Commands:  
Bash  
\- cd /home/projects/ros2\_ws  
\- rm \-rf build install log  
\- colcon build \--symlink-install  
\- source install/setup.bash  
\- ros2 pkg list | grep ucsd\_robocar\_nav2\_pkg

* Colcon build compiles the code. \--symlink-install allows you to change Python files without rebuilding every single time.

### 11.1.1 Needed commands 

Step 1\) Changes per file to do for calibration of camera: 

- nano src/ucsd\_robocar\_hub2/ucsd\_robocar\_nav2\_pkg/config/node\_config.yaml  
  - All components: 1   
  - Camera nav calibration: 1   
  - sensor\_visualization: 1 (for lidar testing)   
  - camera\_nav: 0  
- nano src/ucsd\_robocar\_hub2/ucsd\_robocar\_nav2\_pkg/config/car\_config.yaml  
  - Oakd: 1  
  - vesc\_without\_odom: 1

Step 2\) Come back to this once you finish calibrations and don’t forget to source then rebuild the docker\! 

- nano src/ucsd\_robocar\_hub2/ucsd\_robocar\_nav2\_pkg/config/node\_config.yaml  
  - All components: 1   
  - Camera nav calibration: 0   
  - sensor\_visualization: 0 (for lidar testing)   
  - camera\_nav: 1  
- nano src/ucsd\_robocar\_hub2/ucsd\_robocar\_nav2\_pkg/config/car\_config.yaml  
  - Oakd: 1  
  - vesc\_without\_odom: 1  
- nano /home/projects/ros2\_ws/src/ucsd\_robocar\_hub2/ucsd\_robocar\_lane\_detection2\_pkg/config/ros\_racer\_calibration.yaml  
  - This file is for modifying PID values\! 

### 11.1.2 Color Calibration

The camera is seeing the raw feed before we filter it. To filter effectively, we need to understand how HSV (Hue, Saturation, Value) colors work.

![][image68]

* Hue (H): Often referred to as a degree and goes between 0 and 180\. An H value of 0 is red. Since we want to track yellow (the dots in the middle of the road), we expect a value around 30\.  
* Saturation (S) and Value (V):  
  * If the S value gets too low (left to right), we only see white.  
  * If the V value gets too low (up and down), we only see black values.  
  * There is no problem with V or S being too high, as that gives us a pure color.

![][image69]  
Anything that is accepted (True) will be passed through as white, and everything else will be black (False). With the default values, everything is white.  
To filter out all images except yellow, set the lowH and highH to roughly 25 and 35\.  
![][image70]  
Adjust the sliders until you get what you want.

* Tuning Tip: Start with lowS and lowV about halfway. If the bright spots are disappearing, allow more S (lower the slider). If the shadows aren't showing up, allow more V.  
* Inverted\_filter: Whatever color you selected to "track," this slider will invert it. This is useful when the road color is consistent and you want to track all road markers (yellow dashed lines, white lanes, etc.).

![][image71]  
If you still have noise (speckles) in the background, adjust the following:

* gray\_thresh: Sets a threshold on what is considered approximately gray; only white pixels pass, turning small background noise to black.  
* Erosion\_iterations: The higher this value, the more times the kernel is convolved, shrinking pixel noise. Note that this also shrinks the detected road marker.  
* Dilation\_iterations: Used to fix the shrinking caused by erosion. This undoes the effects of erosion on the road marker (enlarging pixel values) without bringing back the noise that was already filtered out.

### 11.1.3 Line/Lane Calibration

This part of the calibration manipulates image dimensions, road line geometry, and steering behavior parameters.  
![][image72]

* min\_width / max\_width: Filters based on the size of the dotted lines found. For example, setting the min to 15 will eliminate smaller lines in the distance because they are too thin.  
* number\_of\_lines: Correlates to the number of lines found in the road to use during calculation. If set to 4, only up to 4 lines will be used.

Error Threshold Calibration The Error\_threshold specifies the acceptable error the robot considers as "no error."

* Everything inside the two vertical red bars (error bounds) will be ignored.  
* Only detected road lines outside the error bounds are used to determine the steering angle.

![][image73]

* Straight Path: If the error bars are too wide, the robot assumes zero error and will not change its steering angle, potentially causing "drifting."  
* Curved Path: As the distance between error bounds decreases, the robot steers toward road lines that are closest to it (looking down). As the distance increases, the robot steers toward lines further away (looking ahead).

Camera Alignment and Cropping  
![][image74]

* camera\_centerline: Used to calibrate the actual center position of the camera frame. To calibrate, align a ruler along the center of the car and toggle the slider until the green vertical bar lines up directly in the middle of the ruler.  
* frame\_width: Used to crop the image horizontally.  
* rows\_to\_watch: Used to crop the image vertically.  
* rows\_offset: Provides a vertical pan adjustment; the higher the offset, the further down it looks.

### 11.1.4 Actuator Calibration

This section identifies the speeds the robot should go and adjusts the steering sensitivity. A PID controller is implemented on the steering values.  
![][image75]  
Steering Parameters:

* Kp\_steering: Proportional error term.  
* Ki\_steering: Integral error term.  
* Kd\_steering: Derivative error term.  
* Steering\_mode:  
  * Mode\_0: Sets max left (for fixing offset).  
  * Mode\_1: Sets straight steering limit.  
  * Mode\_2: Sets max right steering limit.

Throttle Calibration: To calibrate the throttle, set three separate values.

* Throttle\_mode:  
  * Mode\_0: Sets zero\_throttle (neutral).  
  * Mode\_1: Sets max\_throttle.  
  * Mode\_2: Sets min\_throttle.

Note on Saving: The value currently set on the slider is saved to the calibration file in real-time for that specific mode. For example, if you are on Mode\_0 with a value of 1000 and switch to Mode\_1, the value 1000 is saved for Mode\_0.  
![][image76]  
The system response plot shows the relationship between max throttle, min throttle, and error threshold. This implements throttle scheduling based on tracking error.

* If the error is less than the error threshold, the robot uses max throttle.  
* If the tracking error is high (e.g., 0.4), the throttle command decreases (e.g., to roughly 0.37).

Important: Always build\_ros2 after closing the camera calibration program. The calibration overwrites ros\_racer\_config.yaml, but if not compiled, the values will be overwritten by defaults on the next startup.  
Known Bug: Editing VESC parameters in the GUI can be buggy. It is recommended to edit them manually in the yaml file located at: /home/projects/ros2\_ws/src/ucsd\_robocar\_hub2/ucsd\_robocar\_lane\_detection2\_pkg/config/

`lane_guidance_node:`   
  `ros__parameters:`   
    `Kp_steering : for you to figure out`  
    `Ki_steering : for you to figure out`  
    `Kd_steering : for you to figure out`  
    `zero_throttle  :  0`   
    `max_throttle : 0.382`   
    `min_throttle : 0.363`   
    `error_threshold : for you to figure out`  
    `max_right_steering : 1`   
    `max_left_steering : -1`  
`vesc_twist_node:`   
  `ros__parameters:`   
    `max_potential_rpm : 20000`   
    `steering_polarity : 1`   
    `throttle_polarity : 1`   
    `zero_throttle  : 0`  
    `max_throttle : 0.382`  
    `min_throttle : 0.363`   
    `max_right_steering : 1`  
    `straight_steering : 0`

    `max_left_steering : -1`

### 11.1.5 Camera Navigation

Only proceed with this section AFTER you have gone through the calibration procedure above.

1. Safety: Take the robot off the test stand and put it on the track. Be ready to shutdown if it drifts.  
2. Rebuild: Remember, if you make even a single change ANYWHERE in your code (including .yaml files), you must rebuild the package.

Configuration Steps (ROS2):

1. Source the environment: source\_ros2  
2. Modify car\_config.yaml to turn on vesc\_without\_odom and your camera.  
3. Modify node\_config.yaml to activate all\_components and the camera\_nav launch file (ensure camera\_nav\_calibration is off).  
4. Build and Launch:

build\_ros2  
ros2 launch ucsd\_robocar\_nav2\_pkg all\_nodes.launch.py

Debugging: If the robot deviates from the path, use the debugger to check environment lighting or filtering issues.

* Turn on debugger: ros2 param set /lane\_detection\_node debug\_cv 1  
* Turn off debugger: ros2 param set /lane\_detection\_node debug\_cv 0

# UCSD CLUSTER ACCESS GUIDE

UCSD CLUSTER GUIDE 

Do this at end of quarter 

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

[image38]: (image data omitted)

[image39]: (image data omitted)

[image40]: (image data omitted)

[image41]: (image data omitted)

[image42]: (image data omitted)

[image43]: (image data omitted)

[image44]: (image data omitted)

[image45]: (image data omitted)

[image46]: (image data omitted)

[image47]: (image data omitted)

[image48]: (image data omitted)

[image49]: (image data omitted)

[image50]: (image data omitted)

[image51]: (image data omitted)

[image52]: (image data omitted)

[image53]: (image data omitted)

[image54]: (image data omitted)

[image55]: (image data omitted)

[image56]: (image data omitted)

[image57]: (image data omitted)

[image58]: (image data omitted)

[image59]: (image data omitted)

[image60]: (image data omitted)

[image61]: (image data omitted)

[image62]: (image data omitted)

[image63]: (image data omitted)

[image64]: (image data omitted)

[image65]: (image data omitted)

[image66]: (image data omitted)

[image67]: (image data omitted)

[image68]: (image data omitted)

[image69]: (image data omitted)

[image70]: (image data omitted)

[image71]: (image data omitted)

[image72]: (image data omitted)

[image73]: (image data omitted)

[image74]: (image data omitted)

[image75]: (image data omitted)

[image76]: (image data omitted)