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
	import ch.adolio.display.ui.inspector.entry.BlendModeInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.PickerListInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextureSmoothingInspectorEntry;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import feathers.controls.PickerList;
	import starling.display.BlendMode;
	import starling.textures.TextureSmoothing;

	public class PickerListInspectorEntryTest implements ITest
	{
		public function execute():void
		{
			testPickerList();
			testBlendMode();
			testTextureSmoothing();
		}

		private function testPickerList():void
		{
			var items:Array = [{ label:"A", value:"a" }, { label:"B", value:"b" }, { label:"C", value:"c" }];
			var value:String = "b";
			var receivedItem:Object;
			var setterCalls:int = 0;
			var entry:PickerListInspectorEntry = new PickerListInspectorEntry("Pick", items,
				function():String { return value; },
				function(item:Object):void { receivedItem = item; value = item.value; setterCalls++; });

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				Assert.equalsInt(entry.pickerList.selectedIndex, 1, "Initial selection");
				Assert.isTrue(entry.isEnabled, "Writable entry enabled");

				// user selection applied, with the whole item
				entry.pickerList.selectedIndex = 2;
				Assert.isTrue(receivedItem == items[2], "Setter receives the item");
				Assert.isTrue(value == "c", "Value applied: " + value);
				Assert.equalsInt(setterCalls, 1, "Setter calls after selection");

				// refresh is silent
				value = "a";
				entry.refresh();
				Assert.equalsInt(entry.pickerList.selectedIndex, 0, "Refreshed selection");
				Assert.equalsInt(setterCalls, 1, "Setter calls after refresh");

				// programmatic selection, silent by default
				entry.setSelectedItem("b");
				Assert.equalsInt(entry.pickerList.selectedIndex, 1, "Programmatic selection");
				Assert.isTrue(value == "a", "Programmatic selection not applied: " + value);
				entry.setSelectedItem("c", false);
				Assert.isTrue(value == "c", "Programmatic selection with callback applied: " + value);
				Assert.equalsInt(setterCalls, 2, "Setter calls after programmatic selection");

				// items update, selection from the current value
				value = "y";
				entry.updateItems([{ label:"X", value:"x" }, { label:"Y", value:"y" }]);
				Assert.equalsInt(entry.pickerList.dataProvider.length, 2, "Updated items count");
				Assert.equalsInt(entry.pickerList.selectedIndex, 1, "Selection after items update");
				Assert.equalsInt(setterCalls, 2, "Setter calls after items update");

				// refresh & programmatic selection use the updated items
				value = "x";
				entry.refresh();
				Assert.equalsInt(entry.pickerList.selectedIndex, 0, "Refreshed selection after items update");
				entry.setSelectedItem("y");
				Assert.equalsInt(entry.pickerList.selectedIndex, 1, "Programmatic selection after items update");

				// value without item: no selection, no setter call
				value = "missing";
				entry.refresh();
				Assert.equalsInt(entry.pickerList.selectedIndex, -1, "No selection for a value without item");
				entry.setSelectedItem("missing", false);
				Assert.equalsInt(setterCalls, 2, "No setter call without selected item");
			}
			finally
			{
				entry.removeFromParent(true);
			}

			// read-only
			var readOnlyEntry:PickerListInspectorEntry = new PickerListInspectorEntry("Read-only", items, function():String { return "a"; });
			Assert.isFalse(readOnlyEntry.isEnabled, "Read-only entry disabled");
			readOnlyEntry.dispose();

			testObjectValues();
		}

		private function testObjectValues():void
		{
			var first:Object = new Object();
			var second:Object = new Object();
			var items:Array = [{ label:"None", value:null }, { label:"First", value:first }, { label:"Second", value:second }];
			var value:Object = first;
			var entry:PickerListInspectorEntry = new PickerListInspectorEntry("Objects", items,
				function():Object { return value; },
				function(item:Object):void { value = item.value; });

			try
			{
				// initial selection, before any refresh
				Assert.equalsInt(entry.pickerList.selectedIndex, 1, "Initial selection of an object value");

				// items update
				value = second;
				entry.updateItems([{ label:"Second", value:second }, { label:"First", value:first }]);
				Assert.equalsInt(entry.pickerList.selectedIndex, 0, "Selection of an object value after items update");

				// null value
				value = null;
				entry.updateItems(items);
				Assert.equalsInt(entry.pickerList.selectedIndex, 0, "Selection of a null value");
			}
			finally
			{
				entry.dispose();
			}
		}

		private function testBlendMode():void
		{
			var blendMode:String = BlendMode.ADD;
			var entry:BlendModeInspectorEntry = new BlendModeInspectorEntry("Blend mode",
				function():String { return blendMode; },
				function(value:String):void { blendMode = value; });

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				Assert.isTrue(entry.pickerList.selectedItem.value == BlendMode.ADD, "Initial blend mode: " + entry.pickerList.selectedItem.value);

				// the setter receives the value, not the item
				entry.pickerList.selectedIndex = findIndexOfValue(entry.pickerList, BlendMode.MULTIPLY);
				Assert.isTrue(blendMode == BlendMode.MULTIPLY, "Blend mode applied: " + blendMode);
			}
			finally
			{
				entry.removeFromParent(true);
			}

			// read-only
			var readOnlyEntry:BlendModeInspectorEntry = new BlendModeInspectorEntry("Read-only", function():String { return BlendMode.ADD; });
			Assert.isFalse(readOnlyEntry.isEnabled, "Read-only blend mode entry disabled");
			readOnlyEntry.dispose();
		}

		private function testTextureSmoothing():void
		{
			var smoothing:String = TextureSmoothing.BILINEAR;
			var entry:TextureSmoothingInspectorEntry = new TextureSmoothingInspectorEntry("Smoothing",
				function():String { return smoothing; },
				function(value:String):void { smoothing = value; });

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				Assert.isTrue(entry.pickerList.selectedItem.value == TextureSmoothing.BILINEAR, "Initial smoothing: " + entry.pickerList.selectedItem.value);

				entry.pickerList.selectedIndex = findIndexOfValue(entry.pickerList, TextureSmoothing.NONE);
				Assert.isTrue(smoothing == TextureSmoothing.NONE, "Smoothing applied: " + smoothing);
			}
			finally
			{
				entry.removeFromParent(true);
			}

			// read-only
			var readOnlyEntry:TextureSmoothingInspectorEntry = new TextureSmoothingInspectorEntry("Read-only", function():String { return TextureSmoothing.NONE; });
			Assert.isFalse(readOnlyEntry.isEnabled, "Read-only smoothing entry disabled");
			readOnlyEntry.dispose();
		}

		private static function findIndexOfValue(pickerList:PickerList, value:Object):int
		{
			for (var i:int = 0; i < pickerList.dataProvider.length; i++)
			{
				if (pickerList.dataProvider.getItemAt(i).value == value)
					return i;
			}

			throw new Error("No item of value '" + value + "'.");
		}
	}
}
