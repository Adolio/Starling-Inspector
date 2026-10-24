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
	import ch.adolio.display.ui.inspector.panel.DefaultInspectorBody;
	import ch.adolio.display.ui.inspector.panel.InspectorBody;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;

	public class InspectorTabPanelTest implements ITest
	{
		private var _panel:TestTabPanel;
		private var _bodies:Vector.<InspectorBody> = new Vector.<InspectorBody>();

		public function execute():void
		{
			_panel = new TestTabPanel();
			for (var i:int = 0; i < 4; i++)
				_bodies.push(new DefaultInspectorBody(_panel));

			try
			{
				testTabs();
				testBodiesReplacement();
			}
			finally
			{
				disposePanel();
			}
		}

		private function testTabs():void
		{
			Assert.isTrue(_panel.addTab("First", _bodies[0]) == _bodies[0], "Added tab body returned");
			_panel.addTab("Second", _bodies[1]);
			_panel.height = 300;
			Assert.equalsInt(_panel.tabBar.dataProvider.length, 2, "Tabs count");
			Assert.equalsNumber(_bodies[0].width, _panel.width, 0, "Tab body width");

			// selected tab shown once on stage
			_panel.tabBar.selectedIndex = 0;
			InspectorConfiguration.ROOT_LAYER.addChild(_panel);
			Assert.isTrue(_panel.body == _bodies[0], "First tab body shown");

			// tab selection
			_panel.tabBar.selectedIndex = 1;
			Assert.isTrue(_panel.body == _bodies[1], "Second tab body shown");
			Assert.isNotNull(_bodies[1].parent, "Second tab body displayed");
			Assert.isNull(_bodies[0].parent, "First tab body hidden");
		}

		private function testBodiesReplacement():void
		{
			// replacing the selected tab body
			_panel.replaceTabBody(_bodies[1], _bodies[2]);
			Assert.isTrue(_panel.body == _bodies[2], "Replacing body of the selected tab shown");
			Assert.isNull(_bodies[1].parent, "Replaced body hidden");

			// replacing another tab body
			_panel.replaceTabBody(_bodies[0], _bodies[3]);
			Assert.isTrue(_panel.body == _bodies[2], "Selected tab body kept");
			_panel.tabBar.selectedIndex = 0;
			Assert.isTrue(_panel.body == _bodies[3], "Replacing body shown when its tab is selected");
		}

		private function disposePanel():void
		{
			// the panel only disposes the body it shows
			var shownBody:InspectorBody = _panel.body;
			_panel.removeFromParent(true);
			for each (var body:InspectorBody in _bodies)
			{
				if (body != shownBody)
					body.dispose();
			}
		}
	}
}

import ch.adolio.display.ui.inspector.panel.InspectorTabPanel;
import feathers.controls.TabBar;

/** Tab panel exposing its tab bar to select tabs. */
class TestTabPanel extends InspectorTabPanel
{
	public function get tabBar():TabBar
	{
		return _tabBar;
	}
}
