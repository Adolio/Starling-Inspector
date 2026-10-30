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
	import feathers.controls.TextInput;
	import feathers.core.FeathersControl;
	import feathers.events.FeathersEventType;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.display.Sprite;

	public class ColorInspectorEntryTest implements ITest
	{
		private var _color:uint;
		private var _setterCalls:int;

		public function execute():void
		{
			testColor();
			testTyping();
			testSmallHeight();
		}

		private function createEntry(isWritable:Boolean = true):ColorInspectorEntry
		{
			return new ColorInspectorEntry("Color",
				function():uint { return _color; },
				isWritable ? function(value:uint):void { _color = value; _setterCalls++; } : null);
		}

		private function testColor():void
		{
			_color = 0x123456;
			_setterCalls = 0;
			var entry:ColorInspectorEntry = createEntry();

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				// programmatic color & refresh are silent
				entry.setColor(0xABCDEF);
				Assert.equalsInt(_color, 0x123456, "Programmatic color not applied");
				_color = 0xFF8800;
				entry.refresh();
				Assert.equalsInt(_setterCalls, 0, "No setter call");
			}
			finally
			{
				entry.removeFromParent(true);
			}
		}

		private function testTyping():void
		{
			_color = 0x123456;
			_setterCalls = 0;
			var entry:ColorInspectorEntry = createEntry();

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			try
			{
				// typing is applied once committed
				var input:TextInput = findTextInput(entry);
				input.text = "0x00FF00";
				Assert.equalsInt(_color, 0x123456, "Typed color not applied while typing");
				input.dispatchEventWith(FeathersEventType.ENTER);
				Assert.equalsInt(_color, 0x00FF00, "Typed color applied on enter");
				Assert.equalsInt(entry.getColor(), 0x00FF00, "Entry color after enter");
				Assert.equalsInt(_setterCalls, 1, "Setter calls after enter");

				// committing the shown text again changes nothing
				input.dispatchEventWith(FeathersEventType.FOCUS_OUT);
				Assert.equalsInt(_setterCalls, 1, "No setter call when committing the shown text");

				// other notations
				input.text = "#ff8800";
				input.dispatchEventWith(FeathersEventType.ENTER);
				Assert.equalsInt(_color, 0xFF8800, "Color with a hash");
				Assert.isTrue(input.text == "0xFF8800", "Committed color shown: " + input.text);

				input.text = "abcdef";
				input.dispatchEventWith(FeathersEventType.FOCUS_OUT);
				Assert.equalsInt(_color, 0xABCDEF, "Color without prefix applied on focus out");
				Assert.equalsInt(_setterCalls, 3, "Setter calls after other notations");

				// invalid texts rejected, current color shown again
				for each (var text:String in ["", "0x", "#", "0xGG0000", "1234567", "0x1234567"])
				{
					input.text = text;
					input.dispatchEventWith(FeathersEventType.ENTER);
					Assert.equalsInt(_color, 0xABCDEF, "Invalid text '" + text + "' not applied");
					Assert.isTrue(input.text == "0xABCDEF", "Current color shown after invalid text '" + text + "': " + input.text);
				}

				Assert.equalsInt(_setterCalls, 3, "No setter call for invalid texts");
			}
			finally
			{
				entry.removeFromParent(true);
			}
		}

		private function testSmallHeight():void
		{
			// an entry height leaving no room for the color preview
			var preferredHeight:Number = InspectorConfiguration.ENTRY_PREFERRED_HEIGHT;
			InspectorConfiguration.ENTRY_PREFERRED_HEIGHT = 4;
			try
			{
				var entry:ColorInspectorEntry = createEntry();
				Assert.isTrue(findPreview(entry).height > 0, "Color preview shown");
				entry.dispose();
			}
			finally
			{
				InspectorConfiguration.ENTRY_PREFERRED_HEIGHT = preferredHeight;
			}
		}

		//---------------------------------------------------------------------
		//-- Helpers
		//---------------------------------------------------------------------

		private static function findTextInput(entry:ColorInspectorEntry):TextInput
		{
			return findChildOfType(entry, TextInput) as TextInput;
		}

		private static function findPreview(entry:ColorInspectorEntry):DisplayObject
		{
			// the color preview is the only child which is not a Feathers component
			for (var i:int = 0; i < entry.numChildren; i++)
			{
				if (entry.getChildAt(i) is Sprite && !(entry.getChildAt(i) is FeathersControl))
					return entry.getChildAt(i);
			}

			throw new Error("No color preview.");
		}

		private static function findChildOfType(container:DisplayObjectContainer, type:Class):DisplayObject
		{
			for (var i:int = 0; i < container.numChildren; i++)
			{
				if (container.getChildAt(i) is type)
					return container.getChildAt(i);
			}

			return null;
		}
	}
}
