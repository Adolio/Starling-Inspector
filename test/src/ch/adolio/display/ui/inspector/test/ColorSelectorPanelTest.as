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
	import ch.adolio.display.ui.inspector.entry.InspectorEntry;
	import ch.adolio.display.ui.inspector.entry.SliderInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.ColorSelectorPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import starling.display.DisplayObject;

	public class ColorSelectorPanelTest implements ITest
	{
		private var _panel:ColorSelectorPanel;

		public function execute():void
		{
			var changes:Array = [];
			_panel = new ColorSelectorPanel();
			_panel.colorChanged.add(function(color:uint):void { changes.push(color); });
			InspectorConfiguration.ROOT_LAYER.addChild(_panel);

			try
			{
				// channels as whole values from 0 to 255
				_panel.color = 0x010203;
				assertChannel("Red", 1);
				assertChannel("Green", 2);
				assertChannel("Blue", 3);
				Assert.equalsInt(changes.length, 0, "No change notified for a set color");

				// every channel value reachable
				findSlider("Red").slider.value = 254;
				Assert.equalsInt(_panel.color, 0xFE0203, "Color after a red change");
				Assert.equalsInt(changes[changes.length - 1], 0xFE0203, "Red change notified");

				findSlider("Blue").slider.value = 0;
				Assert.equalsInt(_panel.color, 0xFE0200, "Color after a blue change");
			}
			finally
			{
				_panel.removeFromParent(true);
			}
		}

		private function assertChannel(title:String, value:Number):void
		{
			var entry:SliderInspectorEntry = findSlider(title);
			Assert.equalsNumber(entry.slider.minimum, 0, 0, title + " minimum");
			Assert.equalsNumber(entry.slider.maximum, 255, 0, title + " maximum");
			Assert.equalsNumber(entry.slider.step, 1, 0, title + " step");
			Assert.equalsNumber(entry.getValue(), value, 0, title + " value");
		}

		private function findSlider(title:String):SliderInspectorEntry
		{
			for each (var entry:DisplayObject in _panel.body.entries)
			{
				if (entry is InspectorEntry && (entry as InspectorEntry).title == title)
					return entry as SliderInspectorEntry;
			}

			throw new Error("No slider '" + title + "'.");
		}
	}
}
