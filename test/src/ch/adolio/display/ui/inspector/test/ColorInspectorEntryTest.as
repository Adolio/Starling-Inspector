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
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.display.ui.inspector.entry.ColorInspectorEntry;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;

	public class ColorInspectorEntryTest implements ITest
	{
		public function execute():void
		{
			var color:uint = 0x123456;
			var setterCalls:int = 0;
			var entry:ColorInspectorEntry = new ColorInspectorEntry("Color",
				function():uint { return color; },
				function(value:uint):void { color = value; setterCalls++; });

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				Assert.isTrue(entry.title == "Color", "Title: " + entry.title);
				Assert.equalsInt(entry.getColor(), 0x123456, "Initial color");

				// programmatic color, silent by default
				entry.setColor(0xABCDEF);
				Assert.equalsInt(entry.getColor(), 0xABCDEF, "Programmatic color");
				Assert.equalsInt(color, 0x123456, "Programmatic color not applied");

				// refresh reads the color again
				color = 0xFF8800;
				entry.refresh();
				Assert.equalsInt(entry.getColor(), 0xFF8800, "Refreshed color");
				Assert.equalsInt(setterCalls, 0, "No setter call");
			}
			finally
			{
				entry.removeFromParent(true);
			}
		}
	}
}
