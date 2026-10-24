// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.test
{
	import ch.adolio.display.ui.inspector.panel.ColorSelectorPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;

	public class ColorConversionTest implements ITest
	{
		public function execute():void
		{
			// channels
			Assert.equalsInt(ColorSelectorPanel.combineRgb(0x12, 0x34, 0x56), 0x123456, "Combined color");
			Assert.equalsInt(ColorSelectorPanel.extractRed(0x123456), 0x12, "Red channel");
			Assert.equalsInt(ColorSelectorPanel.extractGreen(0x123456), 0x34, "Green channel");
			Assert.equalsInt(ColorSelectorPanel.extractBlue(0x123456), 0x56, "Blue channel");
			Assert.equalsInt(ColorSelectorPanel.extractRed(0xFF123456), 0x12, "Red channel ignores the alpha channel");

			// hexadecimal text
			Assert.isTrue(ColorSelectorPanel.colorToHexString(0xFF8800) == "0xFF8800", "Hexadecimal text: " + ColorSelectorPanel.colorToHexString(0xFF8800));
			Assert.isTrue(ColorSelectorPanel.colorToHexString(0xabcdef) == "0xABCDEF", "Upper case hexadecimal text: " + ColorSelectorPanel.colorToHexString(0xabcdef));
			Assert.equalsInt(uint(ColorSelectorPanel.colorToHexString(0x123456)), 0x123456, "Hexadecimal text parsed back");
		}
	}
}
