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
	import ch.adolio.display.ui.inspector.InspectorConfiguration;
	import ch.adolio.utils.InspectionUtils;
	import feathers.controls.Tree;
	import feathers.controls.renderers.DefaultTreeItemRenderer;
	import feathers.controls.renderers.ITreeItemRenderer;
	import feathers.data.ArrayHierarchicalCollection;
	import starling.display.DisplayObject;
	import starling.display.DisplayObjectContainer;
	import starling.events.Event;

	/**
	 * A display list inspector panel
	 */
	public class DisplayListInspectorPanel extends InspectorPanel
	{
		// core
		protected var _root:DisplayObjectContainer;
		protected var _includeRoot:Boolean;
		protected var _tree:Tree;

		// state
		protected var _isInitialized:Boolean;
		private var _isRefreshingTree:Boolean;

		/** Used to ignore certain objects from the tree. */
		public var ignoreList:Vector.<DisplayObject> = new Vector.<DisplayObject>();

		/**
		 * Creates a panel showing the display list of a container as a tree.
		 *
		 * @param root The container whose display list is shown
		 * @param includeRoot Whether the root itself is an item of the tree, or only its children
		 */
		public function DisplayListInspectorPanel(root:DisplayObjectContainer, includeRoot:Boolean)
		{
			super();

			_root = root;
			_includeRoot = includeRoot;

			title = "Display List Explorer";

			// display list tree
			_tree = new Tree();
			_tree.styleName = InspectorConfiguration.STYLE_NAME_TREE;
			addEntry(_tree);

			// the selection drives the object inspector, the panel being shown or not
			_tree.addEventListener(Event.CHANGE, onSelectedItemChanged);

			_tree.itemRendererFactory = function():ITreeItemRenderer
			{
				var itemRenderer:DefaultTreeItemRenderer = new DefaultTreeItemRenderer();
				itemRenderer.labelField = "text";
				return itemRenderer;
			};

			initialize();
		}

		private function initialize():void
		{
			refreshTree();
			_isInitialized = true;
		}

		private function refreshTree():void
		{
			// keep track of selected object
			var selectedDisplayObject:DisplayObject = _tree.selectedItem != null ? _tree.selectedItem.displayObject : null;

			// setup data provider
			var dataProvider:ArrayHierarchicalCollection = new ArrayHierarchicalCollection();
			var rootItem:Object;
			if (_includeRoot)
			{
				// build root item
				rootItem = new Object();
				rootItem.parent = null;
				buildEntriesRecursively(_root, rootItem);
				dataProvider.addItemAt(rootItem, 0);
			}
			else
			{
				// build children of root item
				for (var i:int = 0; i < _root.numChildren; i++)
				{
					var rootObject:DisplayObject = _root.getChildAt(i);
					if (ignoreList.indexOf(rootObject) != -1)
						continue;

					rootItem = new Object();
					rootItem.parent = null;
					buildEntriesRecursively(rootObject, rootItem);
					dataProvider.addItemAt(rootItem, i);
				}
			}

			// replace the tree content & re-select previously selected object, leaving the object inspector as it is
			_isRefreshingTree = true;
			_tree.dataProvider = dataProvider;

			if (selectedDisplayObject)
				selectObject(selectedDisplayObject);

			_isRefreshingTree = false;
		}

		private function buildEntriesRecursively(displayObject:DisplayObject, item:Object):void
		{
			item.text = InspectionUtils.findObjectName(displayObject);
			item.displayObject = displayObject;

			if (displayObject is DisplayObjectContainer)
			{
				var container:DisplayObjectContainer = displayObject as DisplayObjectContainer;
				if (container.numChildren > 0)
				{
					item.children = new Array();
					for (var i:int = 0; i < container.numChildren; i++)
					{
						var childDisplayObject:DisplayObject = container.getChildAt(i);
						if (ignoreList.indexOf(childDisplayObject) != -1)
							continue;

						var childItem:Object = new Object();
						childItem.parent = item;
						item.children.push(childItem);

						buildEntriesRecursively(childDisplayObject, childItem);
					}
				}
			}
		}

		/**
		 * Selects the item of a display object & opens its parents, which inspects the object with the shared object
		 * inspector. Nothing happens for an object without item.
		 */
		public function selectObject(object:DisplayObject):void
		{
			var item:Object = findItemOfObject(object);
			if (item)
			{
				// select item & force to open all parents
				_tree.selectedItem = item;
				openItemParentsRecursively(item);
				_tree.invalidate(); // enforce refreshing the size of the tree
			}
		}

		/** Opens the branches of all the parents of a tree item. */
		public function openItemParentsRecursively(item:Object):void
		{
			if (item.parent != null)
			{
				_tree.toggleBranch(item.parent, true);
				openItemParentsRecursively(item.parent);
			}
		}

		/**
		 * Returns the tree item of a display object, <code>null</code> when it has none. An item holds the
		 * <code>displayObject</code>, its <code>text</code>, its <code>parent</code> item & its <code>children</code>
		 * items.
		 */
		public function findItemOfObject(object:DisplayObject):Object
		{
			// data provider not ready yet
			if (_tree.dataProvider == null)
				return null;

			var len:int = _tree.dataProvider.getLength();
			for (var i:int = 0; i < len; i++)
			{
				var item:Object = _tree.dataProvider.getItemAt(i);
				var foundItem:Object = findChildItemOfObject(item, object);
				if (foundItem != null)
					return foundItem;
			}

			return null;
		}

		/** Returns the item of a display object among an item & its descendants, <code>null</code> when none has it. */
		public function findChildItemOfObject(item:Object, needle:DisplayObject):Object
		{
			// found!
			if (item.displayObject == needle)
				return item;

			// no children
			if (!item.hasOwnProperty("children"))
				return null;

			// browse children
			var children:Array = item.children;
			for (var i:int = 0; i < children.length; i++)
			{
				var childItem:Object = children[i];
				var foundItem:Object = findChildItemOfObject(childItem, needle);
				if (foundItem != null)
					return foundItem;
			}

			return null;
		}

		override public function updateEntries():void
		{
			super.updateEntries();

			refreshTree();

			// follow the tree content
			if (_isHeightFromContent)
				setupHeightFromContent();
		}

		private function onSelectedItemChanged(event:Event):void
		{
			// selection changes of a refresh are not choices of the user
			if (_isRefreshingTree)
				return;

			// nothing selected
			if (_tree.selectedItem == null)
			{
				ObjectInspectorPanel.instance.object = null;
				return;
			}

			if (ObjectInspectorPanel.instance.object == _tree.selectedItem.displayObject)
				return;

			ObjectInspectorPanel.instance.object = _tree.selectedItem.displayObject;
		}
	}
}