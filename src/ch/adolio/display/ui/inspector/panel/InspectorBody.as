// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.ui.inspector.panel
{
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.display.ui.inspector.entry.InspectorEntry;
	import ch.adolio.display.ui.inspector.entry.SeparatorInspectorEntry;
	import starling.display.DisplayObject;
	import starling.display.Quad;
	import starling.display.Sprite;
	import starling.events.Event;

	/**
	 * Body of a panel, holding its entries over a background.
	 *
	 * <p>Entries are shown in the entries container set by subclasses (see <code>DefaultInspectorBody</code>). A body
	 * without one keeps the entries without showing them, & shows its content its own way.</p>
	 */
	public class InspectorBody extends Sprite
	{
		protected var _inspector:InspectorPanel;

		protected var _preferredWidth:Number = 100;
		protected var _preferredHeight:Number = 100;

		private var _bg:Quad;
		protected var _entriesContainer:Sprite;
		protected var _entries:Vector.<DisplayObject> = new Vector.<DisplayObject>();

		/** Creates a body for a panel, given to its entries (<code>null</code> for a body without panel). */
		public function InspectorBody(inspector:InspectorPanel)
		{
			_inspector = inspector;

			// setup background
			_bg = new Quad(1, 1, InspectorConfiguration.COLOR_PANEL_BODY_BACKGROUND_COLOR);
			_bg.alpha = InspectorConfiguration.COLOR_PANEL_BODY_BACKGROUND_ALPHA;
			addChild(_bg);

			addEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
		}

		/** The panel of the body, given to its entries. */
		public function get inspector():InspectorPanel
		{
			return _inspector;
		}

		//---------------------------------------------------------------------
		//-- Entries management
		//---------------------------------------------------------------------

		/** Adds a separator entry showing a title. */
		public function addSeparatorEntry(title:String):SeparatorInspectorEntry
		{
			var inspectorSeparatorEntry:SeparatorInspectorEntry = new SeparatorInspectorEntry(title);
			addEntry(inspectorSeparatorEntry);
			return inspectorSeparatorEntry;
		}

		/** Deprecated: misspelled name of <code>addSeparatorEntry</code>, kept for compatibility. */
		[Deprecated(replacement="addSeparatorEntry")]
		public function addSparatorEntry(title:String):SeparatorInspectorEntry
		{
			return addSeparatorEntry(title);
		}

		/**
		 * Adds an entry, shown in the entries container. A body without entries container (set by subclasses, as
		 * <code>DefaultInspectorBody</code> does) keeps the entry without showing it.
		 */
		public function addEntry(entry:DisplayObject):void
		{
			// setup width
			entry.width = computeEntryWidth();

			// setup inspector if possible
			if (_inspector && entry is InspectorEntry)
				(entry as InspectorEntry).inspector = _inspector;

			// add to entries list
			_entries.push(entry);

			// add to container
			if (_entriesContainer)
				_entriesContainer.addChild(entry);
		}

		/**
		 * Removes the entries, leaving the other children of the entries container.
		 *
		 * @param dispose Whether to dispose the entries as well
		 */
		public function removeEntries(dispose:Boolean = false):void
		{
			for each (var entry:DisplayObject in _entries)
				entry.removeFromParent(dispose);

			_entries.length = 0;
		}

		/** The entries of the body, in their order of display. */
		public function get entries():Vector.<DisplayObject>
		{
			return _entries;
		}

		/**
		 * Sorts the entries by title (by name for display objects which are not inspector entries), and shows them in
		 * that order, in the places of the entries container where entries are.
		 */
		public function sortEntriesAlphabetically():void
		{
			_entries.sort(entriesSorting);

			if (!_entriesContainer)
				return;

			// order of the children, the entries taking the places of entries
			var children:Vector.<DisplayObject> = new Vector.<DisplayObject>();
			var entryIndex:int = 0;
			for (var i:int = 0; i < _entriesContainer.numChildren; i++)
			{
				var child:DisplayObject = _entriesContainer.getChildAt(i);
				children.push(_entries.indexOf(child) != -1 ? _entries[entryIndex++] : child);
			}

			for (i = 0; i < children.length; i++)
				_entriesContainer.setChildIndex(children[i], i);
		}

		/**
		 * Orders two entries by title (by name for display objects which are not inspector entries), regardless of the
		 * case.
		 */
		public function entriesSorting(a:DisplayObject, b:DisplayObject):Number
		{
			var aName:String = findSortingName(a);
			var bName:String = findSortingName(b);

			// names differing only by the case keep a stable order
			var order:int = compareNames(aName.toLowerCase(), bName.toLowerCase());
			return order != 0 ? order : compareNames(aName, bName);
		}

		private static function findSortingName(entry:DisplayObject):String
		{
			var name:String = entry is InspectorEntry ? (entry as InspectorEntry).title : entry.name;
			return name ? name : "";
		}

		private static function compareNames(a:String, b:String):int
		{
			return a < b ? -1 : (a > b ? 1 : 0);
		}

		//---------------------------------------------------------------------
		//-- Event handlers
		//---------------------------------------------------------------------

		protected function onAddedToStage(e:Event):void
		{
			removeEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
			addEventListener(Event.REMOVED_FROM_STAGE, onRemovedFromStage);
		}

		protected function onRemovedFromStage(e:Event):void
		{
			removeEventListener(Event.REMOVED_FROM_STAGE, onRemovedFromStage);
			addEventListener(Event.ADDED_TO_STAGE, onAddedToStage);
		}

		//---------------------------------------------------------------------
		//-- Size management
		//---------------------------------------------------------------------

		/** Sets the height of the body to the height of its entries container, when it has one. */
		public function setupHeightFromContent():void
		{
			// update height
			if (_entriesContainer)
				height = _entriesContainer.height;
		}

		protected function computeEntryWidth():Number
		{
			return _preferredWidth;
		}

		override public function get width():Number
		{
			return _preferredWidth;
		}

		override public function set width(value:Number):void
		{
			_preferredWidth = value;

			if (_entriesContainer)
				_entriesContainer.width = value;
			_bg.width = value;

			var entryWidth:Number = computeEntryWidth();
			for each (var entry:DisplayObject in _entries)
				 entry.width = entryWidth;
		}

		override public function get height():Number
		{
			return _preferredHeight;
		}

		override public function set height(value:Number):void
		{
			_preferredHeight = value;

			if (_entriesContainer)
				_entriesContainer.height = value;
			_bg.height = value;
		}
	}
}