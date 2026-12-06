/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20230628 (64-bit version)
 * Copyright (c) 2000 - 2023 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of SSDT-BATT.aml, Sun Dec  6 23:06:00 2026
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x00001003 (4099)
 *     Revision         0x02
 *     Checksum         0x07
 *     OEM ID           "L450"
 *     OEM Table ID     "BATT"
 *     OEM Revision     0x00000000 (0)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20200110 (538968336)
 */
DefinitionBlock ("", "SSDT", 2, "L450", "BATT", 0x00000000)
{
    External (_SB_.LID_, UnknownObj)
    External (_SB_.LID_._LID, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPC_.EC__, DeviceObj)
    External (_SB_.PCI0.LPC_.EC__.AC__._PSR, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPC_.EC__.ATMC, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPC_.EC__.BATM, MutexObj)
    External (_SB_.PCI0.LPC_.EC__.BATW, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPC_.EC__.BRNS, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPC_.EC__.EVNT, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPC_.EC__.FNST, MethodObj)    // 0 Arguments
    External (_SB_.PCI0.LPC_.EC__.HCMU, FieldUnitObj)
    External (_SB_.PCI0.LPC_.EC__.HFNI, FieldUnitObj)
    External (_SB_.PCI0.LPC_.EC__.HFSP, FieldUnitObj)
    External (_SB_.PCI0.LPC_.EC__.HIID, FieldUnitObj)
    External (_SB_.PCI0.LPC_.EC__.HKEY.DHKC, IntObj)
    External (_SB_.PCI0.LPC_.EC__.HKEY.MHKE, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPC_.EC__.HKEY.MHKQ, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPC_.EC__.HKEY.WGWK, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.LPC_.EC__.HSPA, FieldUnitObj)
    External (_SB_.PCI0.VID_.GLIS, MethodObj)    // 1 Arguments
    External (_SB_.PCI0.XHCI.PR2_, FieldUnitObj)
    External (_SB_.PCI0.XHCI.PR2M, FieldUnitObj)
    External (_SB_.PCI0.XHCI.PR3_, FieldUnitObj)
    External (_SB_.PCI0.XHCI.PR3M, FieldUnitObj)
    External (_SB_.PCI0.XHCI.XRST, IntObj)
    External (_SB_.SLPB, DeviceObj)
    External (_SI_._SST, MethodObj)    // 1 Arguments
    External (_TZ_.THM0, ThermalZoneObj)
    External (ACST, IntObj)
    External (AUDC, MethodObj)    // 2 Arguments
    External (AWON, MethodObj)    // 1 Arguments
    External (BRLV, FieldUnitObj)
    External (CHKC, FieldUnitObj)
    External (CHKE, FieldUnitObj)
    External (CMPR, FieldUnitObj)
    External (CSUM, MethodObj)    // 1 Arguments
    External (D80P, FieldUnitObj)
    External (F1LD, FieldUnitObj)
    External (FFCL, FieldUnitObj)
    External (FNID, IntObj)
    External (IFRS, MethodObj)    // 2 Arguments
    External (IOEN, FieldUnitObj)
    External (IOST, FieldUnitObj)
    External (ISWK, FieldUnitObj)
    External (LIDB, FieldUnitObj)
    External (NBCF, IntObj)
    External (NVSS, MethodObj)    // 1 Arguments
    External (OSC4, FieldUnitObj)
    External (PNTF, MethodObj)    // 1 Arguments
    External (PWRS, FieldUnitObj)
    External (RRBF, IntObj)
    External (SCRM, FieldUnitObj)
    External (SPS_, IntObj)
    External (UCMS, MethodObj)    // 1 Arguments
    External (USBR, FieldUnitObj)
    External (VBRC, MethodObj)    // 1 Arguments
    External (VBTD, MethodObj)    // 0 Arguments
    External (VCMS, MethodObj)    // 2 Arguments
    External (VIGD, FieldUnitObj)
    External (VSLD, MethodObj)    // 1 Arguments
    External (WAKI, PkgObj)
    External (WVIS, IntObj)
    External (XHCI, FieldUnitObj)

    Method (B1B2, 2, NotSerialized)
    {
        Return ((Arg0 | (Arg1 << 0x08)))
    }

    Method (B1B4, 4, NotSerialized)
    {
        Local0 = Arg3
        Local0 = (Arg2 | (Local0 << 0x08))
        Local0 = (Arg1 | (Local0 << 0x08))
        Local0 = (Arg0 | (Local0 << 0x08))
        Return (Local0)
    }

    Method (\_WAK, 1, NotSerialized)  // _WAK: Wake
    {
        If ((0x03 == Arg0))
        {
            If (CondRefOf (\_SB.LID))
            {
                Notify (\_SB.LID, 0x80) // Status Change
            }

            If (CondRefOf (\_SI._SST))
            {
                \_SI._SST (One)
            }
        }

        D80P = (Arg0 << 0x04)
        If (((Arg0 == Zero) || (Arg0 >= 0x05)))
        {
            Return (WAKI) /* External reference */
        }

        \SPS = Zero
        \_SB.PCI0.LPC.EC.HCMU = Zero
        \_SB.PCI0.LPC.EC.EVNT (One)
        \_SB.PCI0.LPC.EC.HKEY.MHKE (One)
        \_SB.PCI0.LPC.EC.FNST ()
        \UCMS (0x0D)
        \LIDB = Zero
        If ((Arg0 == One))
        {
            \FNID = \_SB.PCI0.LPC.EC.HFNI /* External reference */
        }

        If ((Arg0 == 0x03))
        {
            \NVSS (Zero)
            \PWRS = \_SB.PCI0.LPC.EC.AC._PSR ()
            If (\OSC4)
            {
                \PNTF (0x81)
            }

            If ((\ACST != \_SB.PCI0.LPC.EC.AC._PSR ()))
            {
                \_SB.PCI0.LPC.EC.ATMC ()
            }

            If (\SCRM)
            {
                \_SB.PCI0.LPC.EC.HFSP = 0x07
            }

            \IOEN = Zero
            \IOST = Zero
            If ((\ISWK == One))
            {
                If (\_SB.PCI0.LPC.EC.HKEY.DHKC)
                {
                    \_SB.PCI0.LPC.EC.HKEY.MHKQ (0x6070)
                }
            }

            If (\FFCL)
            {
                \IFRS (0x03, Zero)
            }

            If (\VIGD)
            {
                \_SB.PCI0.VID.GLIS (\_SB.LID._LID ())
                If (\WVIS)
                {
                    \VBTD ()
                }
            }
            ElseIf (\WVIS)
            {
                \_SB.PCI0.VID.GLIS (\_SB.LID._LID ())
                \VBTD ()
            }

            \VCMS (One, \_SB.LID._LID ())
            \AWON (Zero)
            If (\CMPR)
            {
                Notify (\_SB.SLPB, 0x02) // Device Wake
                \CMPR = Zero
            }

            If ((\USBR || \_SB.PCI0.XHCI.XRST))
            {
                If (((\XHCI == 0x02) || (\XHCI == 0x03)))
                {
                    Local0 = Zero
                    Local0 = (\_SB.PCI0.XHCI.PR3 & 0xFFFFFFC0)
                    \_SB.PCI0.XHCI.PR3 |= Local0 /* External reference */
                    Local0 = Zero
                    Local0 = (\_SB.PCI0.XHCI.PR2 & 0xFFFF8000)
                    \_SB.PCI0.XHCI.PR2 |= Local0 /* External reference */
                }
            }
        }

        If ((Arg0 == 0x04))
        {
            \NVSS (Zero)
            \_SB.PCI0.LPC.EC.HSPA = Zero
            \PWRS = \_SB.PCI0.LPC.EC.AC._PSR ()
            If (\OSC4)
            {
                \PNTF (0x81)
            }

            \_SB.PCI0.LPC.EC.ATMC ()
            If (\SCRM)
            {
                \_SB.PCI0.LPC.EC.HFSP = 0x07
            }

            If (!\NBCF)
            {
                If (\VIGD)
                {
                    \_SB.PCI0.LPC.EC.BRNS ()
                }
                Else
                {
                    \VBRC (\BRLV)
                }
            }

            Local0 = \AUDC (Zero, Zero)
            Local0 &= One
            If ((Local0 == Zero))
            {
                F1LD = Zero
            }
            Else
            {
                F1LD = One
            }

            \IOEN = Zero
            \IOST = Zero
            If ((\ISWK == 0x02))
            {
                If (\_SB.PCI0.LPC.EC.HKEY.DHKC)
                {
                    \_SB.PCI0.LPC.EC.HKEY.MHKQ (0x6080)
                }
            }

            If (\_SB.PCI0.XHCI.XRST)
            {
                If (((\XHCI == 0x02) || (\XHCI == 0x03)))
                {
                    Local0 = Zero
                    Local0 = (\_SB.PCI0.XHCI.PR3 & 0xFFFFFFC0)
                    \_SB.PCI0.XHCI.PR3 |= Local0 /* External reference */
                    Local0 = Zero
                    Local0 = (\_SB.PCI0.XHCI.PR2 & 0xFFFF8000)
                    \_SB.PCI0.XHCI.PR2 |= Local0 /* External reference */
                }
            }
        }

        \_SB.PCI0.LPC.EC.BATW (Arg0)
        \_SB.PCI0.LPC.EC.HKEY.WGWK (Arg0)
        Notify (\_TZ.THM0, 0x80) // Status Change
        \VSLD (\_SB.LID._LID ())
        If (\VIGD)
        {
            \_SB.PCI0.VID.GLIS (\_SB.LID._LID ())
        }
        ElseIf (\WVIS)
        {
            \_SB.PCI0.VID.GLIS (\_SB.LID._LID ())
        }

        If ((Arg0 < 0x04))
        {
            If (((\RRBF & 0x02) || (B1B2 (\_SB.PCI0.LPC.EC.WAK0, \_SB.PCI0.LPC.EC.WAK1) & 0x02)))
            {
                Local0 = (Arg0 << 0x08)
                Local0 = (0x2013 | Local0)
                \_SB.PCI0.LPC.EC.HKEY.MHKQ (Local0)
            }
        }

        If ((Arg0 == 0x04))
        {
            Local0 = Zero
            Local1 = \CSUM (Zero)
            If ((Local1 != \CHKC))
            {
                Local0 = One
                \CHKC = Local1
            }

            Local1 = \CSUM (One)
            If ((Local1 != \CHKE))
            {
                Local0 = One
                \CHKE = Local1
            }

            If (Local0)
            {
                Notify (\_SB, Zero) // Bus Check
            }
        }

        B1B2 (\_SB.PCI0.LPC.EC.WAK0, \_SB.PCI0.LPC.EC.WAK1) = Zero
        \RRBF = Zero
        Local2 = (Arg0 << 0x04)
        Local2 |= 0x0E
        D80P = Local2
        Return (WAKI) /* External reference */
    }

    Scope (\_GPE)
    {
        Method (_L0D, 0, NotSerialized)  // _Lxx: Level-Triggered GPE, xx=0x00-0xFF
        {
            Local0 = B1B2 (\_SB.PCI0.LPC.EC.WAK0, \_SB.PCI0.LPC.EC.WAK1)
            \RRBF = Local0
            Sleep (0x0A)
            If ((Local0 & 0x02)){}
            If ((Local0 & 0x04))
            {
                Notify (\_SB.LID, 0x02) // Device Wake
            }

            If ((Local0 & 0x08))
            {
                Notify (\_SB.SLPB, 0x02) // Device Wake
            }

            If ((Local0 & 0x10))
            {
                Notify (\_SB.SLPB, 0x02) // Device Wake
            }

            If ((Local0 & 0x40)){}
            If ((Local0 & 0x80))
            {
                Notify (\_SB.SLPB, 0x02) // Device Wake
            }

            B1B2 (\_SB.PCI0.LPC.EC.WAK0, \_SB.PCI0.LPC.EC.WAK1) = Zero
        }
    }

    Scope (\_SB.PCI0.LPC.EC)
    {
        OperationRegion (CORX, EmbeddedControl, Zero, 0x0100)
        Field (CORX, ByteAcc, NoLock, Preserve)
        {
            Offset (0x01), 
            Offset (0x02), 
            Offset (0x03), 
            Offset (0x05), 
            Offset (0x06), 
            Offset (0x09), 
            Offset (0x0C), 
            Offset (0x0E), 
            Offset (0x0F), 
            Offset (0x10), 
            Offset (0x23), 
            Offset (0x26), 
            Offset (0x27), 
            Offset (0x28), 
            Offset (0x29), 
            Offset (0x2A), 
            Offset (0x31), 
            Offset (0x32), 
            Offset (0x34), 
            Offset (0x36), 
            Offset (0x46), 
            Offset (0x47), 
            Offset (0x49), 
            Offset (0x4C), 
            WAK0,   8, 
            WAK1,   8, 
            Offset (0x78), 
            Offset (0x80), 
            Offset (0x81), 
            Offset (0x83), 
            Offset (0x88), 
            Offset (0x8D), 
            Offset (0x8F), 
            Offset (0xB0), 
            Offset (0xC8), 
            Offset (0xCC), 
            Offset (0xED)
        }

        Field (CORX, ByteAcc, NoLock, Preserve)
        {
            Offset (0xA0), 
            BRC0,   8, 
            BRC1,   8, 
            BFC0,   8, 
            BFC1,   8, 
            BAC0,   8, 
            BAC1,   8, 
            BVO0,   8, 
            BVO1,   8
        }

        Field (CORX, ByteAcc, NoLock, Preserve)
        {
            Offset (0xA0), 
            BBM0,   8, 
            BBM1,   8
        }

        Field (CORX, ByteAcc, NoLock, Preserve)
        {
            Offset (0xA0), 
            BDC0,   8, 
            BDC1,   8, 
            BDV0,   8, 
            BDV1,   8, 
            BSN0,   8, 
            BSN1,   8
        }

        Field (CORX, ByteAcc, NoLock, Preserve)
        {
            Offset (0xA0), 
            CH00,   8, 
            CH01,   8, 
            CH02,   8, 
            CH03,   8
        }

        Field (CORX, ByteAcc, NoLock, Preserve)
        {
            Offset (0xA0), 
            SBMX,   128
        }

        Field (CORX, ByteAcc, NoLock, Preserve)
        {
            Offset (0xA0), 
            SBDX,   128
        }

        Method (RE1B, 1, NotSerialized)
        {
            OperationRegion (ERAM, EmbeddedControl, Arg0, One)
            Field (ERAM, ByteAcc, NoLock, Preserve)
            {
                BYTE,   8
            }

            Return (BYTE) /* \_SB_.PCI0.LPC_.EC__.RE1B.BYTE */
        }

        Method (RECB, 2, Serialized)
        {
            Arg1 = ((Arg1 + 0x07) >> 0x03)
            Name (TEMP, Buffer (Arg1){})
            Arg1 += Arg0
            Local0 = Zero
            While ((Arg0 < Arg1))
            {
                TEMP [Local0] = RE1B (Arg0)
                Arg0++
                Local0++
            }

            Return (TEMP) /* \_SB_.PCI0.LPC_.EC__.RECB.TEMP */
        }

        Method (GBIF, 3, NotSerialized)
        {
            Acquire (BATM, 0xFFFF)
            If (Arg2)
            {
                HIID = (Arg0 | One)
                Local7 = B1B2 (BBM0, BBM1)
                Local7 >>= 0x0F
                Arg1 [Zero] = (Local7 ^ One)
                HIID = Arg0
                If (Local7)
                {
                    Local1 = (B1B2 (BFC0, BFC1) * 0x0A)
                }
                Else
                {
                    Local1 = B1B2 (BFC0, BFC1)
                }

                Arg1 [0x02] = Local1
                HIID = (Arg0 | 0x02)
                If (Local7)
                {
                    Local0 = (B1B2 (BDC0, BDC1) * 0x0A)
                }
                Else
                {
                    Local0 = B1B2 (BDC0, BDC1)
                }

                Arg1 [One] = Local0
                Divide (Local1, 0x14, Local2, Arg1 [0x05])
                If (Local7)
                {
                    Arg1 [0x06] = 0xC8
                }
                ElseIf (B1B2 (BDV0, BDV1))
                {
                    Divide (0x00030D40, B1B2 (BDV0, BDV1), Local2, Arg1 [0x06])
                }
                Else
                {
                    Arg1 [0x06] = Zero
                }

                Arg1 [0x04] = B1B2 (BDV0, BDV1)
                Local0 = B1B2 (BSN0, BSN1)
                Name (SERN, Buffer (0x06)
                {
                    "     "
                })
                Local2 = 0x04
                While (Local0)
                {
                    Divide (Local0, 0x0A, Local1, Local0)
                    SERN [Local2] = (Local1 + 0x30)
                    Local2--
                }

                Arg1 [0x0A] = SERN /* \_SB_.PCI0.LPC_.EC__.GBIF.SERN */
                HIID = (Arg0 | 0x06)
                Arg1 [0x09] = RECB (0x0A, 0x80)
                HIID = (Arg0 | 0x04)
                Name (BTYP, Buffer (0x05)
                {
                     0x00, 0x00, 0x00, 0x00, 0x00                     // .....
                })
                BTYP = B1B4 (CH00, CH01, CH02, CH03)
                Arg1 [0x0B] = BTYP /* \_SB_.PCI0.LPC_.EC__.GBIF.BTYP */
                HIID = (Arg0 | 0x05)
                Arg1 [0x0C] = RECB (0x0A, 0x80)
            }
            Else
            {
                Arg1 [One] = 0xFFFFFFFF
                Arg1 [0x05] = Zero
                Arg1 [0x06] = Zero
                Arg1 [0x02] = 0xFFFFFFFF
            }

            Release (BATM)
            Return (Arg1)
        }

        Method (GBST, 4, NotSerialized)
        {
            Acquire (BATM, 0xFFFF)
            If ((Arg1 & 0x20))
            {
                Local0 = 0x02
            }
            ElseIf ((Arg1 & 0x40))
            {
                Local0 = One
            }
            Else
            {
                Local0 = Zero
            }

            If ((Arg1 & 0x07)){}
            Else
            {
                Local0 |= 0x04
            }

            If (((Arg1 & 0x07) == 0x07))
            {
                Local0 = 0x04
                Local1 = Zero
                Local2 = Zero
                Local3 = Zero
            }
            Else
            {
                HIID = Arg0
                Local3 = B1B2 (BVO0, BVO1)
                If (Arg2)
                {
                    Local2 = (B1B2 (BRC0, BRC1) * 0x0A)
                }
                Else
                {
                    Local2 = B1B2 (BRC0, BRC1)
                }

                Local1 = B1B2 (BAC0, BAC1)
                If ((Local1 >= 0x8000))
                {
                    If ((Local0 & One))
                    {
                        Local1 = (0x00010000 - Local1)
                    }
                    Else
                    {
                        Local1 = Zero
                    }
                }
                ElseIf (!(Local0 & 0x02))
                {
                    Local1 = Zero
                }

                If (Arg2)
                {
                    Local1 *= Local3
                    Local1 %= 0x03E8
                }
            }

            Arg3 [Zero] = Local0
            Arg3 [One] = Local1
            Arg3 [0x02] = Local2
            Arg3 [0x03] = Local3
            Release (BATM)
            Return (Arg3)
        }
    }
}

