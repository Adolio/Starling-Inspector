// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.panel
{
	import ch.adolio.display.ui.inspector.entry.TextInputInspectorEntry;
	import org.osflash.signals.Signal;

	/** Panel editing the minimum, the maximum & the step of a slider, shared by the slider entries. */
	public class SliderConfigPanel extends InspectorPanel
	{
		// UI elements
		private var _minTextInput:TextInputInspectorEntry;
		private var _maxTextInput:TextInputInspectorEntry;
		private var _stepTextInput:TextInputInspectorEntry;

		// events
		/** Dispatched with the new minimum typed by the user: <code>function(min:Number):void</code>. */
		public var minChanged:Signal = new Signal(Number);
		/** Dispatched with the new maximum typed by the user: <code>function(max:Number):void</code>. */
		public var maxChanged:Signal = new Signal(Number);
		/** Dispatched with the new step typed by the user: <code>function(step:Number):void</code>. */
		public var stepChanged:Signal = new Signal(Number);

		// values
		private var _min:Number = 0;
		private var _max:Number = 0;
		private var _step:Number = 0;

		/** Creates a panel showing slider limits & step. */
		public function SliderConfigPanel(min:Number, max:Number, step:Number)
		{
			_min = min;
			_max = max;
			_step = step;

			super(true, true, false);

			// setup title
			title = "Slider Config";
		}

		override protected function createEntries():void
		{
			// create text inputs, a text which is not a number leaving its value as it is
			_minTextInput = new TextInputInspectorEntry("Min",
				function():String { return _min.toString(); },
				function(text:String):void
				{
					var value:Number = parseValue(text);
					if (!isNaN(value))
					{
						_min = value;
						minChanged.dispatch(_min);
					}
				});
			addEntry(_minTextInput);

			_maxTextInput = new TextInputInspectorEntry("Max",
				function():String { return _max.toString(); },
				function(text:String):void
				{
					var value:Number = parseValue(text);
					if (!isNaN(value))
					{
						_max = value;
						maxChanged.dispatch(_max);
					}
				});
			addEntry(_maxTextInput);

			_stepTextInput = new TextInputInspectorEntry("Step",
				function():String { return _step.toString(); },
				function(text:String):void
				{
					var value:Number = parseValue(text);
					if (!isNaN(value))
					{
						_step = value;
						stepChanged.dispatch(_step);
					}
				});
			addEntry(_stepTextInput);
		}

		/** Returns the number of a text, <code>NaN</code> when the text is not a number (an empty text included). */
		private static function parseValue(text:String):Number
		{
			return text != null && text.length > 0 ? Number(text) : NaN;
		}

		public function set min(value:Number):void
		{
			_min = value;
			_minTextInput.setText(value.toString());
		}

		public function set max(value:Number):void
		{
			_max = value;
			_maxTextInput.setText(value.toString());
		}

		public function set step(value:Number):void
		{
			_step = value;
			_stepTextInput.setText(value.toString());
		}
	}
}