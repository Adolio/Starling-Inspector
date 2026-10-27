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
	import feathers.controls.TabBar;
	import feathers.data.ListCollection;
	import starling.display.Quad;
	import starling.events.Event;

	/**
	 * Panel showing one body among several, chosen with a tab bar. The panel owns its tab bodies.
	 */
	public class InspectorTabPanel extends InspectorPanel
	{
		protected var _tabBarBackground:Quad;
		protected var _tabBar:TabBar;

		/** Creates a tab panel without tab: see <code>addTab</code>. */
		public function InspectorTabPanel()
		{
			// create tab bar & tab bar background for first size call
			_tabBar = new TabBar();
			_tabBar.customTabStyleName = InspectorConfiguration.STYLE_NAME_TAB_TOGGLE_BUTTON;
			_tabBarBackground = new Quad(1, 1, InspectorConfiguration.COLOR_TAB_BAR_BACKGROUND_COLOR);

			super();

			// remove default container
			body = null;

			// setup tab bar background
			_tabBarBackground.y = _header.height;
			addChild(_tabBarBackground);

			// setup tab bar
			_tabBar.dataProvider = new ListCollection();
			_tabBar.width = width;
			_tabBar.y = _header.height;
			addChild(_tabBar);
			_tabBar.validate();
		}

		/** Disposes the panel with all its tab bodies, shown or not. */
		override public function dispose():void
		{
			// the hidden tab bodies, the shown one being disposed with the children
			for (var i:int = 0; i < _tabBar.dataProvider.length; i++)
			{
				var tabBody:InspectorBody = _tabBar.dataProvider.getItemAt(i).body;
				if (tabBody != _body)
					tabBody.dispose();
			}

			// dispose parent
			super.dispose();

			// nullify references
			_tabBarBackground = null;
			_tabBar = null;
		}

		protected function setupTabContentFromTabBar():void
		{
			// setup body for currently selected tab index, none without valid selection
			var index:int = _tabBar.selectedIndex;
			body = index >= 0 && index < _tabBar.dataProvider.length ? _tabBar.dataProvider.getItemAt(index).body : null;
		}

		/**
		 * Adds a tab showing a given body, and returns the body. The first tab added is selected.
		 *
		 * <p>The panel owns the body: it disposes it when the body is replaced or when the panel is disposed.</p>
		 */
		public function addTab(id:String, body:InspectorBody):InspectorBody
		{
			// create new tab
			_tabBar.dataProvider.addItem({ label: id, body: body });

			// select the first tab
			if (_tabBar.selectedIndex < 0)
				_tabBar.selectedIndex = 0;

			// setup tab content
			body.width = computeBodyWidth();
			body.height = computeBodyHeight();

			// adjust body container
			_tabBar.validate();
			_bodyContainer.y = _tabBar.y + _tabBar.height;
			_tabBarBackground.height = _tabBar.height;

			// follow the content
			if (_isHeightFromContent)
				setupHeightFromContent();

			return body;
		}

		/**
		 * Index of the selected tab, -1 when there is no tab.
		 *
		 * <p>The body of the selected tab is shown once the panel is on stage.</p>
		 */
		public function get selectedTabIndex():int
		{
			return _tabBar.selectedIndex;
		}

		public function set selectedTabIndex(value:int):void
		{
			_tabBar.selectedIndex = value;
		}

		/** Replaces the body of a tab, and disposes the replaced body. */
		public function replaceTabBody(previousBody:InspectorBody, newBody:InspectorBody):void
		{
			var selectedIndex:int = _tabBar.selectedIndex;

			var len:int = _tabBar.dataProvider.length;
			for (var i:int = 0; i < len; i++)
			{
				var item:Object = _tabBar.dataProvider.getItemAt(i);
				if (item.body == previousBody)
				{
					// update tab item
					_tabBar.dataProvider.setItemAt({ label:item.label, body:newBody }, i);

					// update active body if selected index was the replaced body
					if (selectedIndex == i)
						body = newBody;

					// the panel owns its tab bodies
					if (previousBody != newBody)
						previousBody.dispose();

					// follow the content
					if (_isHeightFromContent)
						setupHeightFromContent();

					return;
				}
			}
		}

		// override to take the top bar into account
		override public function computeBodyHeight():Number
		{
			return height - _tabBar.height - _header.height - _footer.height;
		}

		/** The content height includes the tab bar & the tallest tab body, so that it stays the same when switching tabs. */
		override protected function computeContentHeight():Number
		{
			// tallest tab body (no tab yet during the construction)
			var bodiesHeight:Number = 0;
			var tabsCount:int = _tabBar.dataProvider ? _tabBar.dataProvider.length : 0;
			for (var i:int = 0; i < tabsCount; i++)
			{
				var tabBody:InspectorBody = _tabBar.dataProvider.getItemAt(i).body;
				tabBody.setupHeightFromContent();
				bodiesHeight = Math.max(bodiesHeight, tabBody.height);
			}

			_tabBar.validate();
			return _header.height + _tabBar.height + bodiesHeight + _footer.height;
		}

		//---------------------------------------------------------------------
		//-- Event handlers
		//---------------------------------------------------------------------

		override protected function onAddedToStage(e:Event):void
		{
			// call parent
			super.onAddedToStage(e);

			// refresh selected index
			setupTabContentFromTabBar();
		}

		override protected function registerToEvents():void
		{
			// call parent
			super.registerToEvents();

			// register to events
			_tabBar.addEventListener(Event.CHANGE, onTabSelectionChanged);
		}

		override protected function unregisterFromEvents():void
		{
			// call parent
			super.unregisterFromEvents();

			// unregister from events
			_tabBar.removeEventListener(Event.CHANGE, onTabSelectionChanged);
		}

		private function onTabSelectionChanged(e:Event):void
		{
			setupTabContentFromTabBar();
		}

		//---------------------------------------------------------------------
		//-- Size management
		//---------------------------------------------------------------------

		override public function set width(value:Number):void
		{
			super.width = value;

			// resize tabs bar
			_tabBar.width = width;
			_tabBarBackground.width = width;
			_tabBar.validate();
		}
	}
}