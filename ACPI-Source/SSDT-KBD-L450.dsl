/*
 * SSDT-KBD-L450 -- ThinkPad L450 VoodooPS2 configuration (no EC query overrides)
 *
 * Derived from the repository's SSDT-KBD.aml (decompiled with iasl 20230628).
 * Change vs. original: removed Scope(_SB.PCI0.LPC.EC) { _Q14, _Q15 }.
 * Those methods already exist in the L450 DSDT; redefining them without the
 * _Q14->XQ14 / _Q15->XQ15 renames makes the table fail to load (AE_ALREADY_EXISTS).
 * Brightness keys are expected to be handled by BrightnessKeys.kext instead.
 * Everything else (_DSM profile selection, RMCF touchpad overrides) is unchanged.
 */
DefinitionBlock ("", "SSDT", 2, "L450", "KBD_L450", 0x00000000)
{
    External (_SB_.PCI0.LPC_.KBD_, DeviceObj)

    Scope (_SB.PCI0.LPC.KBD)
    {
        Method (_DSM, 4, NotSerialized)  // _DSM: Device-Specific Method
        {
            If (!Arg2)
            {
                Return (Buffer (One)
                {
                     0x03                                             // .
                })
            }

            Return (Package (0x04)
            {
                "RM,oem-id", 
                "LENOVO", 
                "RM,oem-table-id", 
                "Thinkpad_ClickPad"
            })
        }

        Name (RMCF, Package (0x02)
        {
            "Synaptics TouchPad", 
            Package (0x28)
            {
                "BogusDeltaThreshX", 
                0x0320, 
                "BogusDeltaThreshY", 
                0x0320, 
                "Clicking", 
                ">y", 
                "DragLockTempMask", 
                0x00040004, 
                "DynamicEWMode", 
                ">n", 
                "FakeMiddleButton", 
                ">n", 
                "ForceTouchMode", 
                Zero, 
                "HWResetOnStart", 
                ">y", 
                "PalmNoAction When Typing", 
                ">y", 
                "ScrollResolution", 
                0xC8, 
                "SmoothInput", 
                ">y", 
                "UnsmoothInput", 
                ">y", 
                "Thinkpad", 
                ">y", 
                "EdgeBottom", 
                Zero, 
                "FingerZ", 
                0x1E, 
                "MaxTapTime", 
                0x05F5E100, 
                "MouseMultiplierX", 
                0x02, 
                "MouseMultiplierY", 
                0x02, 
                "MouseScrollMultiplierX", 
                0x02, 
                "MouseScrollMultiplierY", 
                0x02
            }
        })
    }
}

