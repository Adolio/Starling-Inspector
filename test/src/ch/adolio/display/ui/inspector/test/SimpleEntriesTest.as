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
	import ch.adolio.display.ui.inspector.entry.ActionInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.CheckInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.PickerListInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.SliderInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextAreaInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextInputInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.ToggleSwitchInspectorEntry;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import starling.display.DisplayObject;
	import starling.events.Event;

	/**
	 * Entries editing a single value with a single component: values written to the object only by the user, entries
	 * editable only with a setter, & listening only while on stage.
	 */
	public class SimpleEntriesTest implements ITest
	{
		public function execute():void
		{
			testCheckEntry();
			testTextInputEntry();
			testActionEntry();
			testEnabling();
		}

		private function testCheckEntry():void
		{
			var value:Boolean = true;
			var setterCalls:int = 0;
			var entry:CheckInspectorEntry = new CheckInspectorEntry("Flag",
				function():Boolean { return value; },
				function(newValue:Boolean):void { value = newValue; setterCalls++; });

			addToStage(entry);
			try
			{
				// user change applied
				entry.check.isSelected = false;
				Assert.isFalse(value, "Value applied");
				Assert.equalsInt(setterCalls, 1, "Setter calls after change");

				// refresh is silent
				value = true;
				entry.refresh();
				Assert.equalsInt(setterCalls, 1, "Setter calls after refresh");

				// programmatic selection, silent by default
				entry.setIsSelected(false);
				Assert.isTrue(value, "Silent selection not applied");
				entry.setIsSelected(true);
				entry.setIsSelected(false, false);
				Assert.isFalse(value, "Selection with callback applied");
				Assert.equalsInt(setterCalls, 2, "Setter calls after selection with callback");
			}
			finally
			{
				entry.removeFromParent(true);
			}
		}

		private function testTextInputEntry():void
		{
			var value:String = "abc";
			var setterCalls:int = 0;
			var entry:TextInputInspectorEntry = new TextInputInspectorEntry("Text",
				function():String { return value; },
				function(newValue:String):void { value = newValue; setterCalls++; });

			addToStage(entry);
			try
			{
				// user change applied
				entry.textInput.text = "abcd";
				Assert.isTrue(value == "abcd", "Value applied: " + value);
				Assert.equalsInt(setterCalls, 1, "Setter calls after change");

				// refresh & programmatic text are silent
				value = "xyz";
				entry.refresh();
				entry.setText("other");
				Assert.isTrue(value == "xyz", "Programmatic text not applied: " + value);
				Assert.equalsInt(setterCalls, 1, "Setter calls after refresh & programmatic text");
			}
			finally
			{
				entry.removeFromParent(true);
			}
		}

		private function testActionEntry():void
		{
			var calls:int = 0;
			var entry:ActionInspectorEntry = new ActionInspectorEntry("Do it", function():void { calls++; });

			addToStage(entry);
			entry.actionButton.dispatchEventWith(Event.TRIGGERED);
			Assert.equalsInt(calls, 1, "Action called");
			entry.removeFromParent();

			// entries only listen while on stage
			entry.actionButton.dispatchEventWith(Event.TRIGGERED);
			Assert.equalsInt(calls, 1, "Action not called off stage");
			entry.dispose();
		}

		private function testEnabling():void
		{
			var getter:Function = function():* { return null; };
			var setter:Function = function(value:*):void {};

			// entries editable with a setter only, even when enabled by the application
			for each (var setterFunc:Function in [setter, null])
			{
				var entries:Array = [
					new CheckInspectorEntry("Check", getter, setterFunc),
					new PickerListInspectorEntry("Picker", [], getter, setterFunc),
					new SliderInspectorEntry("Slider", function():Number { return 0; }, setterFunc),
					new TextAreaInspectorEntry("Area", 40, getter, setterFunc),
					new TextInputInspectorEntry("Input", getter, setterFunc),
					new ToggleSwitchInspectorEntry("Switch", "On", "Off", getter, setterFunc)
				];

				for each (var entry:Object in entries)
				{
					var context:String = entry.title + (setterFunc != null ? " with setter" : " without setter");
					entry.isEnabled = false;
					Assert.isFalse(entry.isEnabled, context + " disabled");
					entry.isEnabled = true;
					Assert.isTrue(entry.isEnabled == (setterFunc != null), context + " enabled only with a setter");
					entry.dispose();
				}
			}
		}

		private function addToStage(entry:DisplayObject):void
		{
			InspectorConfiguration.ROOT_LAYER.addChild(entry);
		}
	}
}
