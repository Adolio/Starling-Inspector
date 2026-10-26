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
	import ch.adolio.display.ui.inspector.entry.TextInputInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.SliderConfigPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import feathers.controls.Button;
	import feathers.events.FeathersEventType;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.events.Event;

	public class SliderInspectorEntryTest implements ITest
	{
		private static const EPSILON:Number = 1e-9;

		private var _value:Number;
		private var _setterCalls:int;
		private var _entry:SliderInspectorEntry;

		public function execute():void
		{
			_value = 0.5;
			_setterCalls = 0;
			_entry = new SliderInspectorEntry("Value",
				function():Number { return _value; },
				function(value:Number):void { _value = value; _setterCalls++; },
				0, 1, 0.1);

			InspectorConfiguration.ROOT_LAYER.addChild(_entry);
			try
			{
				testInitialState();
				testSlider();
				testProgrammaticValue();
				testTextInput();
				testClamping();
				testInvalidText();
				testUnchangedText();
			}
			finally
			{
				_entry.removeFromParent(true);
			}

			testReadOnly();
			testPrecision();
			testConfigPanel();
		}

		private function testConfigPanel():void
		{
			var value:Number = 0.5;
			var setterCalls:int = 0;
			var entry:SliderInspectorEntry = new SliderInspectorEntry("Configurable",
				function():Number { return value; },
				function(newValue:Number):void { value = newValue; setterCalls++; },
				0, 1, 0.1, true);

			InspectorConfiguration.ROOT_LAYER.addChild(entry);
			var configPanel:SliderConfigPanel;
			try
			{
				// the configuration button opens the configuration panel
				(findChild(entry, function(child:DisplayObject):Boolean { return child is Button && (child as Button).label == "c"; }) as Button).dispatchEventWith(Event.TRIGGERED);
				configPanel = findChild(InspectorConfiguration.ROOT_LAYER, function(child:DisplayObject):Boolean { return child is SliderConfigPanel; }) as SliderConfigPanel;
				Assert.isNotNull(configPanel, "Configuration panel opened");
				var minInput:TextInputInspectorEntry = findConfigEntry(configPanel, "Min");
				var maxInput:TextInputInspectorEntry = findConfigEntry(configPanel, "Max");
				var stepInput:TextInputInspectorEntry = findConfigEntry(configPanel, "Step");

				// texts which are not numbers leave the limits as they are
				for each (var text:String in ["", "-", "abc"])
				{
					minInput.textInput.text = text;
					maxInput.textInput.text = text;
					stepInput.textInput.text = text;
					Assert.equalsNumber(entry.slider.minimum, 0, 0, "Minimum kept for the text '" + text + "'");
					Assert.equalsNumber(entry.slider.maximum, 1, 0, "Maximum kept for the text '" + text + "'");
					Assert.equalsNumber(entry.slider.step, 0.1, 0, "Step kept for the text '" + text + "'");
				}

				// limits leaving the value within them
				minInput.textInput.text = "0.2";
				maxInput.textInput.text = "0.9";
				stepInput.textInput.text = "0.05";
				Assert.equalsNumber(entry.slider.minimum, 0.2, EPSILON, "Minimum applied");
				Assert.equalsNumber(entry.slider.maximum, 0.9, EPSILON, "Maximum applied");
				Assert.equalsNumber(entry.slider.step, 0.05, EPSILON, "Step applied");
				Assert.equalsNumber(value, 0.5, 0, "Value within the limits kept");
				Assert.equalsInt(setterCalls, 0, "No setter call for limits leaving the value within them");

				// limits clamping the value apply it to the object
				minInput.textInput.text = "0.7";
				Assert.equalsNumber(value, 0.7, EPSILON, "Value clamped to the new minimum");
				Assert.equalsNumber(entry.getValue(), 0.7, EPSILON, "Entry value clamped to the new minimum");
				maxInput.textInput.text = "0.8";
				minInput.textInput.text = "0.75";
				Assert.equalsNumber(value, 0.75, EPSILON, "Value clamped to the minimum again");
				entry.setValue(0.8);
				value = 0.8;
				maxInput.textInput.text = "0.78";
				Assert.equalsNumber(value, 0.78, EPSILON, "Value clamped to the new maximum");
			}
			finally
			{
				if (configPanel)
					configPanel.close();

				entry.removeFromParent(true);
			}
		}

		private static function findConfigEntry(configPanel:SliderConfigPanel, title:String):TextInputInspectorEntry
		{
			for each (var entry:DisplayObject in configPanel.body.entries)
			{
				if (entry is InspectorEntry && (entry as InspectorEntry).title == title)
					return entry as TextInputInspectorEntry;
			}

			throw new Error("No configuration entry '" + title + "'.");
		}

		private static function findChild(container:DisplayObjectContainer, isSearched:Function):DisplayObject
		{
			for (var i:int = 0; i < container.numChildren; i++)
			{
				if (isSearched(container.getChildAt(i)))
					return container.getChildAt(i);
			}

			return null;
		}

		private function testInitialState():void
		{
			Assert.isTrue(_entry.title == "Value", "Title: " + _entry.title);
			Assert.equalsNumber(_entry.getValue(), 0.5, EPSILON, "Initial value");
			Assert.equalsNumber(_entry.slider.value, 0.5, EPSILON, "Initial slider value");
			Assert.equalsNumber(_entry.slider.minimum, 0, 0, "Slider minimum");
			Assert.equalsNumber(_entry.slider.maximum, 1, 0, "Slider maximum");
			Assert.equalsNumber(_entry.slider.step, 0.1, 0, "Slider step");
			Assert.isTrue(_entry.valueTextInput.text == "0.5", "Initial text: " + _entry.valueTextInput.text);
			Assert.isTrue(_entry.isValueClampingEnabled, "Clamping enabled by default");
			Assert.isTrue(_entry.isEnabled, "Writable entry enabled");
			Assert.equalsInt(_setterCalls, 0, "No setter call at creation");
		}

		private function testSlider():void
		{
			// slider changes are applied by default
			_entry.slider.value = 0.8;
			Assert.equalsNumber(_value, 0.8, EPSILON, "Value applied from the slider");
			Assert.equalsInt(_setterCalls, 1, "Setter calls after slider change");
			Assert.isTrue(_entry.valueTextInput.text == "0.8", "Text follows the slider: " + _entry.valueTextInput.text);

			// slider changes can be kept for the end of the interaction
			_entry.doUpdateValueOnSliderValueChanged = false;
			_entry.slider.value = 0.2;
			Assert.equalsNumber(_value, 0.8, EPSILON, "Value not applied while sliding");
			Assert.equalsNumber(_entry.getValue(), 0.2, EPSILON, "Entry value follows the slider");
			Assert.isTrue(_entry.valueTextInput.text == "0.2", "Text follows the slider: " + _entry.valueTextInput.text);
			Assert.equalsInt(_setterCalls, 1, "Setter calls while sliding");
			_entry.doUpdateValueOnSliderValueChanged = true;
			_entry.refresh();
		}

		private function testProgrammaticValue():void
		{
			// programmatic value, silent by default
			_entry.setValue(0.3);
			Assert.equalsNumber(_entry.getValue(), 0.3, EPSILON, "Programmatic value");
			Assert.equalsNumber(_entry.slider.value, 0.3, EPSILON, "Programmatic slider value");
			Assert.isTrue(_entry.valueTextInput.text == "0.3", "Programmatic text: " + _entry.valueTextInput.text);
			Assert.equalsNumber(_value, 0.8, EPSILON, "Programmatic value not applied");
			Assert.equalsInt(_setterCalls, 1, "Setter calls after programmatic value");

			// refresh reads the value again
			_value = 0.6;
			_entry.refresh();
			Assert.equalsNumber(_entry.getValue(), 0.6, EPSILON, "Refreshed value");
			Assert.isTrue(_entry.valueTextInput.text == "0.6", "Refreshed text: " + _entry.valueTextInput.text);
			Assert.equalsInt(_setterCalls, 1, "Setter calls after refresh");
		}

		private function testTextInput():void
		{
			// typing is not applied by default
			_entry.valueTextInput.text = "0.25";
			Assert.equalsNumber(_value, 0.6, EPSILON, "Typed value not applied while typing");
			Assert.equalsInt(_setterCalls, 1, "Setter calls while typing");

			// enter key applies the typed value
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			Assert.equalsNumber(_value, 0.25, EPSILON, "Typed value applied on enter");
			Assert.equalsNumber(_entry.getValue(), 0.25, EPSILON, "Entry value after enter");
			Assert.equalsInt(_setterCalls, 2, "Setter calls after enter");

			// focus loss applies the typed value
			_entry.valueTextInput.text = "0.75";
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.FOCUS_OUT);
			Assert.equalsNumber(_value, 0.75, EPSILON, "Typed value applied on focus out");
			Assert.equalsInt(_setterCalls, 3, "Setter calls after focus out");

			// typing can be applied right away
			_entry.doUpdateValueOnTextInputValueChanged = true;
			_entry.valueTextInput.text = "0.4";
			Assert.equalsNumber(_value, 0.4, EPSILON, "Typed value applied while typing");
			_entry.doUpdateValueOnTextInputValueChanged = false;

			// enter & focus loss options
			_entry.doUpdateValueOnTextInputEnterKeyPressed = false;
			_entry.doUpdateValueOnTextInputFocusOut = false;
			_entry.valueTextInput.text = "0.9";
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.FOCUS_OUT);
			Assert.equalsNumber(_value, 0.4, EPSILON, "Typed value not applied when disabled");
			_entry.doUpdateValueOnTextInputEnterKeyPressed = true;
			_entry.doUpdateValueOnTextInputFocusOut = true;
		}

		private function testClamping():void
		{
			// typed values clamped to the slider range
			_entry.valueTextInput.text = "5";
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			Assert.equalsNumber(_value, 1, EPSILON, "Typed value clamped to the maximum");

			_entry.valueTextInput.text = "-5";
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			Assert.equalsNumber(_value, 0, EPSILON, "Typed value clamped to the minimum");

			// typed values beyond the range when clamping is disabled
			_entry.isValueClampingEnabled = false;
			_entry.valueTextInput.text = "5";
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			Assert.equalsNumber(_value, 5, EPSILON, "Typed value not clamped");
			Assert.equalsNumber(_entry.getValue(), 5, EPSILON, "Entry value not clamped");
			Assert.equalsNumber(_entry.slider.value, 1, EPSILON, "Slider stays within its range");
			_entry.isValueClampingEnabled = true;
		}

		private function testInvalidText():void
		{
			_value = 0.5;
			_entry.refresh();
			var setterCalls:int = _setterCalls;

			// invalid committed texts rejected, current value shown again
			for each (var text:String in ["-", "1.2.3", "--5", ".", ""])
			{
				_entry.valueTextInput.text = text;
				_entry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
				Assert.equalsNumber(_value, 0.5, 0, "Invalid text '" + text + "' not applied on enter");
				Assert.equalsNumber(_entry.getValue(), 0.5, 0, "Entry value kept after invalid text '" + text + "'");
				Assert.isTrue(_entry.valueTextInput.text == "0.5", "Current value shown after invalid text '" + text + "' on enter: " + _entry.valueTextInput.text);

				_entry.valueTextInput.text = text;
				_entry.valueTextInput.dispatchEventWith(FeathersEventType.FOCUS_OUT);
				Assert.equalsNumber(_value, 0.5, 0, "Invalid text '" + text + "' not applied on focus out");
				Assert.isTrue(_entry.valueTextInput.text == "0.5", "Current value shown after invalid text '" + text + "' on focus out: " + _entry.valueTextInput.text);
			}

			Assert.equalsInt(_setterCalls, setterCalls, "No setter call for invalid texts");

			// invalid texts kept while typing, to let the user go on typing
			_entry.doUpdateValueOnTextInputValueChanged = true;
			_entry.valueTextInput.text = "-";
			Assert.equalsNumber(_value, 0.5, 0, "Invalid text not applied while typing");
			Assert.isTrue(_entry.valueTextInput.text == "-", "Invalid text kept while typing: " + _entry.valueTextInput.text);
			_entry.valueTextInput.text = "0.7";
			Assert.equalsNumber(_value, 0.7, EPSILON, "Valid text applied while typing");
			_entry.doUpdateValueOnTextInputValueChanged = false;
		}

		private function testUnchangedText():void
		{
			// the shown text is rounded
			_value = 0.1234;
			_entry.refresh();
			Assert.isTrue(_entry.valueTextInput.text == "0.123", "Rounded text: " + _entry.valueTextInput.text);
			var setterCalls:int = _setterCalls;

			// committing the shown text does not apply its rounded value
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.FOCUS_OUT);
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			Assert.equalsNumber(_value, 0.1234, 0, "Value kept when committing the shown text");
			Assert.equalsInt(_setterCalls, setterCalls, "No setter call when committing the shown text");

			// same after a slider change
			_entry.slider.value = 0.3;
			setterCalls = _setterCalls;
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.FOCUS_OUT);
			Assert.equalsInt(_setterCalls, setterCalls, "No setter call when committing the text shown by the slider");

			// a committed value applied once
			_entry.valueTextInput.text = "0.5";
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.FOCUS_OUT);
			Assert.equalsNumber(_value, 0.5, EPSILON, "Committed value applied");
			Assert.equalsInt(_setterCalls, setterCalls + 1, "Committed value applied once");

			// a clamped value shown as applied
			_entry.valueTextInput.text = "5";
			_entry.valueTextInput.dispatchEventWith(FeathersEventType.ENTER);
			Assert.equalsNumber(_value, 1, EPSILON, "Clamped value applied");
			Assert.isTrue(_entry.valueTextInput.text == "1", "Clamped value shown: " + _entry.valueTextInput.text);
		}

		private function testReadOnly():void
		{
			var entry:SliderInspectorEntry = new SliderInspectorEntry("Read-only", function():Number { return 0.5; });
			Assert.isFalse(entry.isEnabled, "Read-only slider disabled");
			Assert.isFalse(entry.valueTextInput.isEditable, "Read-only text input not editable");

			entry.isEnabled = true;
			Assert.isFalse(entry.isEnabled, "Read-only slider cannot be enabled");
			entry.dispose();
		}

		private function testPrecision():void
		{
			var getter:Function = function():Number { return 12.3456; };

			// precision from the range
			var entry:SliderInspectorEntry = new SliderInspectorEntry("Precision", getter, null, 0, 5);
			Assert.equalsInt(entry.numberPrecision, 3, "Range below 10");
			entry.setupPrecisionFromRange(50);
			Assert.equalsInt(entry.numberPrecision, 2, "Range below 100");
			entry.setupPrecisionFromRange(500);
			Assert.equalsInt(entry.numberPrecision, 1, "Range below 1000");
			entry.setupPrecisionFromRange(5000);
			Assert.equalsInt(entry.numberPrecision, 0, "Range of 1000 or more");
			entry.dispose();

			// explicit precision used for the text
			entry = new SliderInspectorEntry("Precision", getter, null, 0, 100, 1, false, 1);
			Assert.equalsInt(entry.numberPrecision, 1, "Explicit precision");
			entry.setValue(12.3456);
			Assert.isTrue(entry.valueTextInput.text == "12.3", "Text with explicit precision: " + entry.valueTextInput.text);
			entry.dispose();
		}
	}
}
