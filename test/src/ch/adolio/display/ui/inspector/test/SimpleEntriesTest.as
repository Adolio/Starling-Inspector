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
	import ch.adolio.display.ui.inspector.entry.LabelInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.ObjectReferenceInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.PickerListInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.SliderInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextAreaInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.TextInputInspectorEntry;
	import ch.adolio.display.ui.inspector.entry.ToggleSwitchInspectorEntry;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import starling.display.DisplayObject;
	import starling.display.Sprite;
	import starling.events.Event;

	/**
	 * Entries editing a single value with a single component: check, text input, label, action & object reference.
	 */
	public class SimpleEntriesTest implements ITest
	{
		public function execute():void
		{
			testCheckEntry();
			testTextInputEntry();
			testLabelEntry();
			testActionEntry();
			testObjectReferenceEntry();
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
				Assert.isTrue(entry.title == "Flag", "Title: " + entry.title);
				Assert.isTrue(entry.check.isSelected, "Initial value");
				Assert.isTrue(entry.isEnabled, "Writable entry enabled");

				// user change applied
				entry.check.isSelected = false;
				Assert.isFalse(value, "Value applied");
				Assert.equalsInt(setterCalls, 1, "Setter calls after change");

				// refresh is silent
				value = true;
				entry.refresh();
				Assert.isTrue(entry.check.isSelected, "Refreshed value");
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

			// read-only
			var readOnlyEntry:CheckInspectorEntry = new CheckInspectorEntry("Read-only", function():Boolean { return true; });
			Assert.isFalse(readOnlyEntry.isEnabled, "Read-only entry disabled");
			readOnlyEntry.isEnabled = true;
			Assert.isFalse(readOnlyEntry.isEnabled, "Read-only entry cannot be enabled");
			readOnlyEntry.dispose();
		}

		private function testEnabling():void
		{
			var getter:Function = function():* { return null; };
			var setter:Function = function(value:*):void {};

			// entries editable with a setter only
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
				Assert.isTrue(entry.getText() == "abc", "Initial text: " + entry.getText());
				Assert.isTrue(entry.textInput.isEditable, "Writable entry editable");

				// user change applied
				entry.textInput.text = "abcd";
				Assert.isTrue(value == "abcd", "Value applied: " + value);
				Assert.equalsInt(setterCalls, 1, "Setter calls after change");

				// refresh & programmatic text are silent
				value = "xyz";
				entry.refresh();
				Assert.isTrue(entry.getText() == "xyz", "Refreshed text: " + entry.getText());
				entry.setText("other");
				Assert.isTrue(value == "xyz", "Programmatic text not applied: " + value);
				Assert.equalsInt(setterCalls, 1, "Setter calls after refresh & programmatic text");
			}
			finally
			{
				entry.removeFromParent(true);
			}

			// read-only
			var readOnlyEntry:TextInputInspectorEntry = new TextInputInspectorEntry("Read-only", function():String { return "a"; });
			Assert.isFalse(readOnlyEntry.textInput.isEditable, "Read-only entry not editable");
			readOnlyEntry.dispose();
		}

		private function testLabelEntry():void
		{
			var value:String = "first";
			var entry:LabelInspectorEntry = new LabelInspectorEntry("Label", function():String { return value; });

			addToStage(entry);
			try
			{
				Assert.isNotNull(entry.titleLabel, "Title label");
				Assert.isTrue(entry.valueLabel.text == "first", "Initial text: " + entry.valueLabel.text);

				value = "second";
				entry.refresh();
				Assert.isTrue(entry.valueLabel.text == "second", "Refreshed text: " + entry.valueLabel.text);
			}
			finally
			{
				entry.removeFromParent(true);
			}

			// no title
			var untitledEntry:LabelInspectorEntry = new LabelInspectorEntry("", function():String { return "value"; });
			Assert.isNull(untitledEntry.titleLabel, "No title label");
			untitledEntry.dispose();
		}

		private function testActionEntry():void
		{
			var calls:int = 0;
			var entry:ActionInspectorEntry = new ActionInspectorEntry("Do it", function():void { calls++; });

			addToStage(entry);
			try
			{
				Assert.isTrue(entry.actionButton.label == "Do it", "Button label: " + entry.actionButton.label);

				entry.actionButton.dispatchEventWith(Event.TRIGGERED);
				Assert.equalsInt(calls, 1, "Action called");

				entry.isEnabled = false;
				Assert.isFalse(entry.actionButton.isEnabled, "Button disabled");
			}
			finally
			{
				entry.removeFromParent();
			}

			// entries only listen while on stage
			entry.actionButton.dispatchEventWith(Event.TRIGGERED);
			Assert.equalsInt(calls, 1, "Action not called off stage");
			entry.dispose();
		}

		private function testObjectReferenceEntry():void
		{
			var reference:Object = new Object();
			var requests:int = 0;
			var entry:ObjectReferenceInspectorEntry = new ObjectReferenceInspectorEntry("Reference",
				function():Object { return reference; },
				function():void { requests++; });

			addToStage(entry);
			try
			{
				Assert.isTrue(entry.inspectButton.isEnabled, "Button enabled");
				Assert.isTrue(entry.inspectButton.label == "Inspect [Object]", "Button label: " + entry.inspectButton.label);

				entry.inspectButton.dispatchEventWith(Event.TRIGGERED);
				Assert.equalsInt(requests, 1, "Inspection requested");
			}
			finally
			{
				entry.removeFromParent(true);
			}

			// no reference or no request function
			var nullEntry:ObjectReferenceInspectorEntry = new ObjectReferenceInspectorEntry("Null",
				function():Object { return null; },
				function():void { requests++; });
			Assert.isFalse(nullEntry.inspectButton.isEnabled, "Button disabled without reference");
			nullEntry.dispose();

			var noRequestEntry:ObjectReferenceInspectorEntry = new ObjectReferenceInspectorEntry("No request", function():Object { return reference; });
			Assert.isFalse(noRequestEntry.inspectButton.isEnabled, "Button disabled without request function");
			noRequestEntry.dispose();

			testObjectReferenceRefresh();
		}

		private function testObjectReferenceRefresh():void
		{
			var reference:Object = null;
			var entry:ObjectReferenceInspectorEntry = new ObjectReferenceInspectorEntry("Reference",
				function():Object { return reference; },
				function():void {});

			addToStage(entry);
			try
			{
				Assert.isFalse(entry.inspectButton.isEnabled, "Button disabled without reference");

				// a reference set later
				reference = new Object();
				entry.refresh();
				Assert.isTrue(entry.inspectButton.isEnabled, "Button enabled once the reference is set");
				Assert.isTrue(entry.inspectButton.label == "Inspect [Object]", "Button label of the set reference: " + entry.inspectButton.label);

				// another reference
				var sprite:Sprite = new Sprite();
				sprite.name = "other";
				reference = sprite;
				entry.refresh();
				Assert.isTrue(entry.inspectButton.label == "Inspect other [Sprite]", "Button label of the other reference: " + entry.inspectButton.label);
				sprite.dispose();

				// no reference anymore
				reference = null;
				entry.refresh();
				Assert.isFalse(entry.inspectButton.isEnabled, "Button disabled once the reference is cleared");
			}
			finally
			{
				entry.removeFromParent(true);
			}
		}

		private function addToStage(entry:DisplayObject):void
		{
			InspectorConfiguration.ROOT_LAYER.addChild(entry);
		}
	}
}
