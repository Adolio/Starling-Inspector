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
	import ch.adolio.utils.InspectionUtils;
	import feathers.controls.Button;
	import feathers.controls.Label;
	import starling.events.Event;

	/** Object reference entry. */
	public class ObjectReferenceInspectorEntry extends InspectorEntry
	{
		private var _label:Label;
		private var _inspectButton:Button;
		private var _getterFunc:Function;
		private var _inspectRequestFunc:Function;

		/**
		 * Creates an entry naming a referenced object, with a button to inspect it.
		 *
		 * @param title The title of the entry
		 * @param getterFunc Returns the referenced object: <code>function():Object</code>
		 * @param inspectRequestFunc Called without argument when the button is triggered: <code>function():void</code>.
		 *        The button is disabled without it or without referenced object
		 */
		public function ObjectReferenceInspectorEntry(title:String, getterFunc:Function, inspectRequestFunc:Function = null)
		{
			_title = title;
			_getterFunc = getterFunc;
			_inspectRequestFunc = inspectRequestFunc;

			// label
			_label = new Label();
			_label.styleName = InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_TITLE;
			_label.text = title;
			_label.toolTip = title;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_label.height = _preferredHeight;

			_label.validate();
			addChild(_label);

			// button
			_inspectButton = new Button();
			_inspectButton.styleName = InspectorConfiguration.STYLE_NAME_BUTTON;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_inspectButton.height = _preferredHeight;

			refresh();
			_inspectButton.validate();
			addChild(_inspectButton);

			// setup height from button height
			_preferredHeight = _inspectButton.height;
		}

		override protected function onAddedToStage(e:Event):void
		{
			super.onAddedToStage(e);

			_inspectButton.addEventListener(Event.TRIGGERED, onButtonTriggered);

			refresh();
		}

		override protected function onRemovedFromStage(e:Event):void
		{
			super.onRemovedFromStage(e);

			_inspectButton.removeEventListener(Event.TRIGGERED, onButtonTriggered);
		}

		private function onButtonTriggered(e:Event):void
		{
			if (_inspectRequestFunc)
				_inspectRequestFunc();
		}

		/** Names the referenced object on the button, enabled only when there is an object to inspect. */
		override public function refresh():void
		{
			var value:Object = _getterFunc();
			_inspectButton.isEnabled = value != null && _inspectRequestFunc != null;
			_inspectButton.label = "Inspect " + InspectionUtils.findObjectName(value);
		}

		//---------------------------------------------------------------------
		//-- Accessors
		//---------------------------------------------------------------------

		/** The label showing the title. */
		public function get titleLabel():Label
		{
			return _label;
		}

		/** The button naming the referenced object & requesting its inspection. */
		public function get inspectButton():Button
		{
			return _inspectButton;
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

			_label.x = _paddingLeft;
			_label.width = getLabelWidth();
			_inspectButton.x = _label.x + _label.width + InspectorConfiguration.COMPONENTS_PADDING;
			_inspectButton.width = getAvailableWidthForInputComponents();
		}
	}
}