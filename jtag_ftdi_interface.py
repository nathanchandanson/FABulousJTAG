import sys
from pyftdi.jtag import JtagEngine
from pyftdi.bits import BitSequence
from pyftdi.ftdi import Ftdi


###########################
# Connection to FTDI chip #
###########################
def connect(jtag_engine, nbr_ftdi):
    Ftdi.show_devices()

    # Connect to FTDI device
    jtag_engine.configure('ftdi://ftdi:4232:1:' + nbr_ftdi + '/1')  # Adjust URL for your device
    print("Connecting to:", 'ftdi://ftdi:4232:1:' + nbr_ftdi + '/1')

##########
# IDCODE #
##########
def idcode(jtag_engine):
    # Writing IDCODE command
    jtag_engine.write_ir(BitSequence('1001', msb=True))
    jtag_engine.sync()
    # Read IDCODE (standard JTAG register)
    idcode = jtag_engine.read_dr(32)
    jtag_engine.sync()
    print(f"IDCODE: {int(idcode):08X}")

###################
# Shift bitstream #
###################
def flash(jtag_engine, bitstream_hex_path):
    jtag_engine.reset()
    # Writing config command
    jtag_engine.write_ir(BitSequence('0101', msb=True))
    # Open hex bitstream
    hex_bitstream = open(bitstream_hex_path, "r")
    hex_content = hex_bitstream.readlines()
    hex_bitstream.close()
    bitstream_line_txt = ""
    for i in range(0,len(hex_content), 4):
        if hex_content[i].rstrip() == "0":
            bitstream_line_txt = "00000000" + bitstream_line_txt
        else:
            bitstream_line_txt = hex_content[i].rstrip() + hex_content[i+1].rstrip() + hex_content[i+2].rstrip() + hex_content[i+3].rstrip() + bitstream_line_txt

    bitstream_line = BitSequence(bytes_=bytes.fromhex(bitstream_line_txt), msb=True)

    jtag_engine.write_dr(bitstream_line.reverse())

##########
# SAMPLE #
##########
def sample(jtag_engine):
    jtag_engine.write_ir(BitSequence('0001', msb=True))
    jtag_engine.go_idle()
    sampled_pins = jtag_engine.read_dr(28*3)
    print("Sampled pins:", sampled_pins)

###########
# PRELOAD #
###########
def preload(jtag_engine, values_to_send):
    jtag_engine.write_ir(BitSequence('0001', msb=True))            # SAMPLE_PRELOAD
    jtag_engine.write_dr(BitSequence(values_to_send, msb=True))    # All inputs on except first one

##########
# EXTEST #
##########
def extest(jtag_engine):
    jtag_engine.write_ir(BitSequence('0110', msb=True))            # EXTEST



jtag = JtagEngine(frequency = 1E04)
connect(jtag, sys.argv[1])
jtag.reset()

if (sys.argv[2] == "idcode"):
    idcode(jtag)
elif (sys.argv[2] == "flash"):
    flash(jtag, sys.argv[3])
elif (sys.argv[2] == "sample"):
    sample(jtag)
elif (sys.argv[2] == "preload"):
    sample(jtag)
elif (sys.argv[2] == "extest"):
    sample(jtag)
else:
    print("Error, command not recognized.")


jtag.close()
