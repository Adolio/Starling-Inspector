// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.entry
{
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.display.ui.inspector.panel.SliderConfigPanel;
	import ch.adolio.utils.InspectionUtils;
	import feathers.controls.Button;
	import feathers.controls.Label;
	import feathers.controls.Slider;
	import feathers.controls.TextInput;
	import feathers.events.FeathersEventType;
	import starling.events.Event;

	/**
	 * Entry editing a <code>Number</code> with a slider & a text input.
	 *
	 * <p>By default, slider changes are applied immediately, typed values once committed (enter key or focus loss),
	 * and typed values are clamped to the slider limits.</p>
	 */
	public class SliderInspectorEntry extends InspectorEntry
	{
		private var _value:Number;
		private var _label:Label;
		private var _slider:Slider;
		private var _valueTextInput:TextInput;
		private var _getterFunc:Function;
		private var _setterFunc:Function;
		private var _isValueClampingEnabled:Boolean = true;

		// value update options
		private var _doUpdateValueOnSliderValueChanged:Boolean = true;
		private var _doUpdateValueOnSliderInteractionEnded:Boolean = false;
		private var _doUpdateValueOnTextInputValueChanged:Boolean = false;
		private var _doUpdateValueOnTextInputFocusOut:Boolean = true;
		private var _doUpdateValueOnTextInputEnterKeyPressed:Boolean = true;
		private var _disableSliderChangeEventReaction:Boolean;
		private var _disableTextInputChangeEventReaction:Boolean;

		// last text shown by the entry
		private var _shownText:String;

		private var _sliderExtraRightPadding:Number = 5;

		// options
		private var _numberPrecision:uint;

		// config
		private static var _configPanel:SliderConfigPanel;
		private var _configButton:Button;

		/**
		 * Disposes the configuration panel shared by the slider entries, when created: the next opening creates a new
		 * one.
		 */
		public static function disposeConfigPanel():void
		{
			if (_configPanel)
			{
				_configPanel.removeFromParent(true);
				_configPanel = null;
			}
		}

		/**
		 * Creates a slider entry.
		 *
		 * @param title The title of the entry
		 * @param getterFunc Returns the value: <code>function():Number</code>
		 * @param setterFunc Applies a value changed by the user: <code>function(value:Number):void</code>, <code>null</code>
		 *        for a read-only entry
		 * @param min The minimum of the slider
		 * @param max The maximum of the slider
		 * @param step The step of the slider
		 * @param showConfigButton Whether to show a button opening the shared configuration panel, to change the limits
		 *        & the step
		 * @param numberPrecision The number of decimals shown, -1 to set it from the range (see
		 *        <code>setupPrecisionFromRange</code>)
		 */
		public function SliderInspectorEntry(title:String,
		                                     getterFunc:Function,
		                                     setterFunc:Function = null,
		                                     min:Number = 0,
		                                     max:Number = 1.0,
		                                     step:Number = 0.1,
		                                     showConfigButton:Boolean = false,
		                                     numberPrecision:int = -1)
		{
			_title = title;
			_getterFunc = getterFunc;
			_setterFunc = setterFunc;

			// setup precision
			if (numberPrecision < 0)
				setupPrecisionFromRange(max - min);
			else
				_numberPrecision = numberPrecision;

			_label = new Label();
			_label.styleName = InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_TITLE;
			_label.text = title;
			_label.toolTip = title;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_label.height = _preferredHeight;

			_label.validate();
			addChild(_label);

			_value = _getterFunc();

			_slider = new Slider();
			_slider.styleName = InspectorConfiguration.STYLE_NAME_SLIDER;
			_slider.minimum = min;
			_slider.maximum = max;
			_slider.step = step;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_slider.height = _preferredHeight;

			_slider.minWidth = 0;
			_slider.value = _value;
			_slider.validate();
			addChild(_slider);

			_valueTextInput = new TextInput();
			_valueTextInput.styleName = InspectorConfiguration.STYLE_NAME_TEXT_INPUT;
			showValue(_slider.value);

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_valueTextInput.height = _preferredHeight;

			_valueTextInput.restrict = "0-9.\\-";
			_valueTextInput.validate();
			addChild(_valueTextInput);

			// setup for read-only
			if (!_setterFunc)
			{
				_slider.isEnabled = false;
				_valueTextInput.isEditable = false;
			}
			// setup configuration
			else if (showConfigButton)
			{
				_configButton = new Button();
				_configButton.styleName = InspectorConfiguration.STYLE_NAME_BUTTON;
				_configButton.label = "c";

				if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				{
					_configButton.width = _preferredHeight;
					_configButton.height = _preferredHeight;
				}

				_configButton.validate();
				addChild(_configButton);
			}

			width = _preferredWidth;
		}

		/**
		 * Shows a value, without clamping it.
		 *
		 * @param value The value to show
		 * @param disableCallback Whether to leave the setter function uncalled
		 */
		public function setValue(value:Number, disableCallback:Boolean = true):void
		{
			_value = value;

			_disableSliderChangeEventReaction = disableCallback;
			_slider.value = value;
			_disableSliderChangeEventReaction = false;

			_disableTextInputChangeEventReaction = disableCallback;
			_valueTextInput.text = formatNumber(value, _numberPrecision);
			_shownText = _valueTextInput.text;
			_disableTextInputChangeEventReaction = false;
		}

		/** Returns the value shown by the entry. */
		public function getValue():Number
		{
			return _value;
		}

		/** Whether typed values & new limits clamp the value to the slider limits (true by default). */
		public function get isValueClampingEnabled():Boolean
		{
			return _isValueClampingEnabled;
		}

		public function set isValueClampingEnabled(value:Boolean):void
		{
			_isValueClampingEnabled = value;
		}

		/**
		 * Setup appropriate number precision from range.
		 *
		 * <p>&lt; 10 -> 3 (.xxx)</p>
		 * <p>10..100 -> 2 (.xx)</p>
		 * <p>100..1000 -> 1 (.x)</p>
		 * <p>&gt; 1000 -> 0 (no floating part)</p>
		 */
		public function setupPrecisionFromRange(range:Number):void
		{
			if (range < 10)
				_numberPrecision = 3;
			else if (range < 100)
				_numberPrecision = 2;
			else if (range < 1000)
				_numberPrecision = 1;
			else
				_numberPrecision = 0;
		}

		/** The number of decimals shown in the text input. */
		public function get numberPrecision():uint
		{
			return _numberPrecision;
		}

		public function set numberPrecision(value:uint):void
		{
			_numberPrecision = value;
		}

		private static function formatNumber(value:Number, precision:int):String
		{
			var pow:Number = Math.pow(10, precision);
			return (Math.round(value * pow) / pow).toString();
		}

		/** Shows a value in the text input, without reacting to the text change. */
		private function showValue(value:Number):void
		{
			_disableTextInputChangeEventReaction = true;
			_valueTextInput.text = formatNumber(value, _numberPrecision);
			_shownText = _valueTextInput.text;
			_disableTextInputChangeEventReaction = false;
		}

		/**
		 * Applies the value of the text input.
		 *
		 * <p>A committed text (enter key or focus loss) is ignored when the user did not edit it, since it shows a
		 * rounded value, and replaced by the current value when it is not a number. A text which is not a number
		 * while typing is kept, to let the user go on typing.</p>
		 *
		 * @param isCommitted Whether the user committed the text, rather than still typing it
		 */
		private function updateValueFromTextInput(isCommitted:Boolean):void
		{
			var text:String = _valueTextInput.text;

			// ignore a committed text that the user did not edit
			if (isCommitted && text == _shownText)
				return;

			// reject a text which is not a number (an empty text included)
			var value:Number = text.length > 0 ? Number(text) : NaN;
			if (isNaN(value))
			{
				if (isCommitted)
					showValue(_value);

				return;
			}

			// clamp value (if enabled)
			_value = _isValueClampingEnabled ? InspectionUtils.clamp(value, _slider.minimum, _slider.maximum) : value;

			// update slider component silently
			_disableSliderChangeEventReaction = true;
			_slider.value = _value;
			_disableSliderChangeEventReaction = false;

			// show the applied value once committed, keep the typed text otherwise
			if (isCommitted)
				showValue(_value);
			else
				_shownText = text;

			// call callback
			if (_setterFunc)
				_setterFunc(_value);
		}

		/** Whether the user can change the value, never for a read-only entry. */
		public function get isEnabled():Boolean
		{
			return _slider.isEnabled;
		}

		public function set isEnabled(value:Boolean):void
		{
			_slider.isEnabled = value && _setterFunc != null;
			_valueTextInput.isEditable = value && _setterFunc != null;
		}

		//---------------------------------------------------------------------
		//-- Event handlers
		//---------------------------------------------------------------------

		override protected function onAddedToStage(e:Event):void
		{
			super.onAddedToStage(e);

			// invalidate components
			_label.invalidate();
			_slider.invalidate();
			_valueTextInput.invalidate();

			// register to events
			_slider.addEventListener(Event.CHANGE, onSliderValueChanged);
			_slider.addEventListener(FeathersEventType.END_INTERACTION, onSliderInteractionEnded);
			_valueTextInput.addEventListener(Event.CHANGE, onTextInputValueChanged);
			_valueTextInput.addEventListener(FeathersEventType.FOCUS_IN, onValueTextInputFocusedIn);
			_valueTextInput.addEventListener(FeathersEventType.FOCUS_OUT, onValueTextInputFocusedOut);
			_valueTextInput.addEventListener(FeathersEventType.ENTER, onValueTextInputEnterKeyPressed);

			if (_configButton)
				_configButton.addEventListener(Event.TRIGGERED, onConfigButtonTriggered);

			// refresh
			refresh();
		}

		override protected function onRemovedFromStage(e:Event):void
		{
			super.onRemovedFromStage(e);

			_slider.removeEventListener(Event.CHANGE, onSliderValueChanged);
			_slider.removeEventListener(FeathersEventType.END_INTERACTION, onSliderInteractionEnded);
			_valueTextInput.removeEventListener(Event.CHANGE, onTextInputValueChanged);
			_valueTextInput.removeEventListener(FeathersEventType.FOCUS_IN, onValueTextInputFocusedIn);
			_valueTextInput.removeEventListener(FeathersEventType.FOCUS_OUT, onValueTextInputFocusedOut);
			_valueTextInput.removeEventListener(FeathersEventType.ENTER, onValueTextInputEnterKeyPressed);

			if (_configButton)
				_configButton.removeEventListener(Event.TRIGGERED, onConfigButtonTriggered);

			if (_configPanel)
			{
				_configPanel.minChanged.remove(onMinValueChanged);
				_configPanel.maxChanged.remove(onMaxValueChanged);
				_configPanel.stepChanged.remove(onStepValueChanged);
			}
		}

		private function onConfigButtonTriggered(e:Event):void
		{
			// create global panel
			if (!_configPanel)
				_configPanel = new SliderConfigPanel(_slider.minimum, _slider.maximum, _slider.step);

			// update config panel title
			_configPanel.title = "Slider Config: " + _label.text;

			// clear listeners
			_configPanel.minChanged.removeAll();
			_configPanel.maxChanged.removeAll();
			_configPanel.stepChanged.removeAll();

			// update default values
			_configPanel.min = _slider.minimum;
			_configPanel.max = _slider.maximum;
			_configPanel.step = _slider.step;

			// add current entry as listener
			_configPanel.minChanged.add(onMinValueChanged);
			_configPanel.maxChanged.add(onMaxValueChanged);
			_configPanel.stepChanged.add(onStepValueChanged);

			// show panel
			InspectorConfiguration.ROOT_LAYER.addChild(_configPanel);

			// if possible, place the new panel aside the current inspector
			if (_inspector)
			{
				_configPanel.x = _inspector.x + _inspector.width + InspectorConfiguration.COMPONENTS_PADDING;
				_configPanel.y = _inspector.y;
			}
		}

		private function onMinValueChanged(value:Number):void
		{
			if (value >= _slider.maximum)
				return;

			_slider.minimum = value;
			updateValueWithLimits();
		}

		private function onMaxValueChanged(value:Number):void
		{
			if (value <= _slider.minimum)
				return;

			_slider.maximum = value;
			updateValueWithLimits();
		}

		private function onStepValueChanged(value:Number):void
		{
			if (value <= 0)
				return;

			_slider.step = value;
			setValue(_value);
		}

		/** Updates the value with new limits (clamped if clamping is enabled), applied to the object when it changed. */
		private function updateValueWithLimits():void
		{
			var previousValue:Number = _value;
			var value:Number = _isValueClampingEnabled ? InspectionUtils.clamp(_value, _slider.minimum, _slider.maximum) : _value;
			setValue(value);

			if (value != previousValue && _setterFunc)
				_setterFunc(value);
		}

		private function onSliderValueChanged(e:Event):void
		{
			if (_disableSliderChangeEventReaction)
				return;

			updateValueFromSlider(_doUpdateValueOnSliderValueChanged);
		}

		private function onSliderInteractionEnded(e:Event):void
		{
			if (_disableSliderChangeEventReaction)
				return;

			updateValueFromSlider(_doUpdateValueOnSliderInteractionEnded);
		}

		private function updateValueFromSlider(doCallSetterFunc:Boolean):void
		{
			_value = _slider.value;
			showValue(_value);

			if (doCallSetterFunc && _setterFunc)
				_setterFunc(_value);
		}

		private function onTextInputValueChanged(e:Event):void
		{
			if (_disableTextInputChangeEventReaction)
				return;

			// update value
			if (_doUpdateValueOnTextInputValueChanged)
				updateValueFromTextInput(false);
		}

		private function onValueTextInputFocusedIn(e:Event):void
		{
			// select the whole text
			_valueTextInput.selectRange(0, _valueTextInput.text.length);
		}

		private function onValueTextInputFocusedOut(e:Event):void
		{
			// update value
			if (_doUpdateValueOnTextInputFocusOut)
				updateValueFromTextInput(true);
		}

		private function onValueTextInputEnterKeyPressed(e:Event):void
		{
			// update value
			if (_doUpdateValueOnTextInputEnterKeyPressed)
				updateValueFromTextInput(true);
		}

		override public function refresh():void
		{
			setValue(_getterFunc(), true);
		}

		//---------------------------------------------------------------------
		//-- Accessors
		//---------------------------------------------------------------------

		/** The label showing the title. */
		public function get titleLabel():Label
		{
			return _label;
		}

		/** The slider of the entry. */
		public function get slider():Slider
		{
			return _slider;
		}

		/** The text input showing & editing the value. */
		public function get valueTextInput():TextInput
		{
			return _valueTextInput;
		}

		/** Whether a slider change is applied immediately (true by default). */
		public function get doUpdateValueOnSliderValueChanged():Boolean
		{
			return _doUpdateValueOnSliderValueChanged;
		}

		public function set doUpdateValueOnSliderValueChanged(value:Boolean):void
		{
			_doUpdateValueOnSliderValueChanged = value;
		}

		/** Whether a slider change is applied once the user releases the slider (false by default). */
		public function get doUpdateValueOnSliderInteractionEnded():Boolean
		{
			return _doUpdateValueOnSliderInteractionEnded;
		}

		public function set doUpdateValueOnSliderInteractionEnded(value:Boolean):void
		{
			_doUpdateValueOnSliderInteractionEnded = value;
		}

		/** Whether a typed value is applied while typing (false by default). */
		public function get doUpdateValueOnTextInputValueChanged():Boolean
		{
			return _doUpdateValueOnTextInputValueChanged;
		}

		public function set doUpdateValueOnTextInputValueChanged(value:Boolean):void
		{
			_doUpdateValueOnTextInputValueChanged = value;
		}

		/** Whether a typed value is applied when the text input loses the focus (true by default). */
		public function get doUpdateValueOnTextInputFocusOut():Boolean
		{
			return _doUpdateValueOnTextInputFocusOut;
		}

		public function set doUpdateValueOnTextInputFocusOut(value:Boolean):void
		{
			_doUpdateValueOnTextInputFocusOut = value;
		}

		/** Whether a typed value is applied when the enter key is pressed (true by default). */
		public function get doUpdateValueOnTextInputEnterKeyPressed():Boolean
		{
			return _doUpdateValueOnTextInputEnterKeyPressed;
		}

		public function set doUpdateValueOnTextInputEnterKeyPressed(value:Boolean):void
		{
			_doUpdateValueOnTextInputEnterKeyPressed = value;
		}

		//---------------------------------------------------------------------
		//-- Size management
		//---------------------------------------------------------------------

		override public function get width():Number
		{
			return _preferredWidth;
		}

		override public function set width(value:Number):void
		{
			_preferredWidth = value;

			// compute components width
			_label.width = getLabelWidth();
			var availableWidth:Number = getAvailableWidthForInputComponents();

			if (_configButton)
				availableWidth -= _configButton.width + InspectorConfiguration.COMPONENTS_PADDING;

			// compute guessed widths
			var sliderWidth:Number = availableWidth * InspectorConfiguration.SLIDER_ENTRY_SLIDER_INPUT_WIDTH_RATIO;
			var textInputWidth:Number =  availableWidth - (sliderWidth + _sliderExtraRightPadding + InspectorConfiguration.COMPONENTS_PADDING);

			// text input min width constraint
			if (!isNaN(InspectorConfiguration.SLIDER_ENTRY_TEXT_INPUT_MIN_WIDTH))
				textInputWidth = Math.max(textInputWidth, InspectorConfiguration.SLIDER_ENTRY_TEXT_INPUT_MIN_WIDTH);

			//  text input max width constraint
			if (!isNaN(InspectorConfiguration.SLIDER_ENTRY_TEXT_INPUT_MAX_WIDTH))
				textInputWidth = Math.min(textInputWidth, InspectorConfiguration.SLIDER_ENTRY_TEXT_INPUT_MAX_WIDTH);

			// update components
			_valueTextInput.width = textInputWidth;
			_slider.width = Math.max(availableWidth - _valueTextInput.width - (_sliderExtraRightPadding + InspectorConfiguration.COMPONENTS_PADDING), 0);

			// place components
			_label.x = _paddingLeft;
			_slider.x = _label.x + _label.width + InspectorConfiguration.COMPONENTS_PADDING;
			_valueTextInput.x = _slider.x + _slider.width + _sliderExtraRightPadding + InspectorConfiguration.COMPONENTS_PADDING;
			if (_configButton)
				_configButton.x = _valueTextInput.x + _valueTextInput.width + InspectorConfiguration.COMPONENTS_PADDING;
		}
	}
}