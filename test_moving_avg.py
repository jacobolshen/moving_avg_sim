import random
from collections import deque
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

@cocotb.test()
async def test_random_stream_with_backpressure(dut):
    # Start a 10 ns period (100 MHz) clock
    cocotb.start_soon(Clock(dut.clk, 10, "ns").start())

    # Reset the module
    dut.rst.value = 1
    dut.in_valid.value = 0
    dut.in_data.value = 0
    dut.out_ready.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.rst.value = 0

    # Python golden model: a 4-element queue initialized to 0
    window = deque([0, 0, 0, 0], maxlen=4)
    expected_outputs = deque()

    samples_to_send = 100
    sent = 0
    received = 0

    while received < samples_to_send:
        # Randomly stall the downstream receiver 30% of the time
        dut.out_ready.value = 1 if random.random() > 0.3 else 0

        # Drive new input if we still have samples left
        if sent < samples_to_send:
            dut.in_valid.value = 1
            next_val = random.randint(0, 1000)
            dut.in_data.value = next_val
        else:
            dut.in_valid.value = 0

        await RisingEdge(dut.clk)

        # Check if output handshake happened on this clock edge
        if dut.out_valid.value == 1 and dut.out_ready.value == 1:
            actual = int(dut.out_data.value)
            expected = expected_outputs.popleft()
            assert actual == expected, f"Mismatch at sample {received}: got {actual}, expected {expected}"
            received += 1

        # Check if input handshake happened on this clock edge
        if dut.in_valid.value == 1 and dut.in_ready.value == 1:
            window.append(int(dut.in_data.value))
            expected_outputs.append(sum(window) // 4)
            sent += 1