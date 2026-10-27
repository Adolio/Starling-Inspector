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
	import feathers.controls.Label;
	import feathers.controls.PickerList;
	import feathers.data.ListCollection;
	import starling.events.Event;

	/** Entry choosing a value among items, in a picker list. */
	public class PickerListInspectorEntry extends InspectorEntry
	{
		private var _label:Label;
		private var _pickerList:PickerList;
		private var _getterFunc:Function;
		private var _setterFunc:Function;

		private var _disableCallback:Boolean = false;
		private var _items:Array;
		private var _itemsList:ListCollection;

		/**
		 * Constructor.
		 *
		 * <p>An item must be an `Object` and must look like: `{ label:"label", value:myObject }`.</p>
		 * <p>Getter function must return a value. The item of that value is selected, none when no item has it.</p>
		 * <p>Setter function must receive the item of type `Object`. It is only called with a selected item.</p>
		 */
		public function PickerListInspectorEntry(title:String, items:Array, getterFunc:Function, setterFunc:Function = null)
		{
			_title = title;
			_items = items;
			_getterFunc = getterFunc;
			_setterFunc = setterFunc;

			_label = new Label();
			_label.styleName = InspectorConfiguration.STYLE_NAME_LABEL_ENTRY_TITLE;
			_label.text = title;
			_label.toolTip = title;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_label.height = _preferredHeight;

			_label.validate();
			addChild(_label);

			_itemsList = new ListCollection();
			for each (var item:Object in items)
				_itemsList.addItem(item);

			_pickerList = new PickerList();
			_pickerList.styleName = InspectorConfiguration.STYLE_NAME_PICKER_LIST;

			if (!isNaN(_preferredHeight) && _preferredHeight > 0)
				_pickerList.height = _preferredHeight;

			_pickerList.dataProvider = _itemsList;
			_pickerList.selectedIndex = findItemIndex(getterFunc());
			_pickerList.isEnabled = _setterFunc != null;
			_pickerList.validate();
			addChild(_pickerList);

			width = _preferredWidth;
		}

		/** Selects the item of a given value, none when no item has it. */
		public function setSelectedItem(value:*, disableCallback:Boolean = true):void
		{
			_disableCallback = disableCallback;
			_pickerList.selectedIndex = findItemIndex(value);
			_disableCallback = false;
		}

		/** Replaces the items, then selects the item of the current value (none when no item has it) silently. */
		public function updateItems(items:Array):void
		{
			_disableCallback = true;

			_items = items;
			_itemsList.removeAll();
			for each (var item:Object in items)
				_itemsList.addItem(item);

			_pickerList.selectedIndex = findItemIndex(_getterFunc());

			_disableCallback = false;
		}

		/** Returns the index of the item of a given value, -1 when no item has it. */
		private function findItemIndex(value:*):int
		{
			for (var i:int = 0; i < _items.length; ++i)
			{
				if (_items[i].value == value)
					return i;
			}

			return -1;
		}

		/** Whether the user can choose an item, never for a read-only entry. */
		public function get isEnabled():Boolean
		{
			return _pickerList.isEnabled;
		}

		public function set isEnabled(value:Boolean):void
		{
			_pickerList.isEnabled = value && _setterFunc != null;
		}

		//---------------------------------------------------------------------
		//-- Event handlers
		//---------------------------------------------------------------------

		override protected function onAddedToStage(e:Event):void
		{
			super.onAddedToStage(e);

			_pickerList.addEventListener(Event.CHANGE, onPickerListValueChanged);

			refresh();
		}

		override protected function onRemovedFromStage(e:Event):void
		{
			super.onRemovedFromStage(e);

			_pickerList.removeEventListener(Event.CHANGE, onPickerListValueChanged);
		}

		private function onPickerListValueChanged(e:Event):void
		{
			if (_setterFunc && !_disableCallback && _pickerList.selectedItem != null)
				_setterFunc(_pickerList.selectedItem);
		}

		//---------------------------------------------------------------------
		//-- Refreshment
		//---------------------------------------------------------------------

		override public function refresh():void
		{
			setSelectedItem(_getterFunc(), true);
		}

		//---------------------------------------------------------------------
		//-- Accessors
		//---------------------------------------------------------------------

		/** The label showing the title. */
		public function get titleLabel():Label
		{
			return _label;
		}

		/** The picker list of the entry. */
		public function get pickerList():PickerList
		{
			return _pickerList;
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
			_pickerList.x = _label.x + _label.width + InspectorConfiguration.COMPONENTS_PADDING;
			_pickerList.width = getAvailableWidthForInputComponents();
		}
	}
}