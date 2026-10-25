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
	import ch.adolio.display.ui.inspector.entry.CheckInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.DefaultInspectorBody;
	import ch.adolio.display.ui.inspector.panel.InspectorBody;
	import ch.adolio.display.ui.inspector.panel.InspectorTabPanel;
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

			testChangesOnStageAddition();
			testHeightFromContent();
		}

		private function testHeightFromContent():void
		{
			var panel:TestTabPanel = new TestTabPanel();
			var shortBody:InspectorBody = new DefaultInspectorBody(panel);
			var tallBody:InspectorBody = new DefaultInspectorBody(panel);
			var otherBody:InspectorBody = new DefaultInspectorBody(panel);
			panel.addTab("Short", shortBody);
			panel.addTab("Tall", tallBody);

			// entries added once the tabs exist
			addEntries(shortBody, 1);
			addEntries(tallBody, 6);

			// height of the tall body content
			var measuredBody:InspectorBody = new DefaultInspectorBody(panel);
			addEntries(measuredBody, 6);
			measuredBody.setupHeightFromContent();
			var tallHeight:Number = measuredBody.height;
			measuredBody.dispose();

			try
			{
				// every tab as tall as the tallest one
				InspectorConfiguration.ROOT_LAYER.addChild(panel);
				Assert.isTrue(panel.body == shortBody, "Short tab shown");
				Assert.equalsNumber(panel.body.height, tallHeight, 1, "Short tab body as tall as the tallest tab");
				var panelHeight:Number = panel.height;

				panel.selectedTabIndex = 1;
				Assert.equalsNumber(panel.body.height, tallHeight, 1, "Tall tab body height");
				Assert.equalsNumber(panel.height, panelHeight, 0, "Panel height kept when switching tabs");

				// a height which is set is kept when a tab is added
				panel.height = panelHeight + 50;
				panel.addTab("Other", otherBody);
				Assert.equalsNumber(panel.height, panelHeight + 50, 0, "Set height kept when adding a tab");
			}
			finally
			{
				var shownBody:InspectorBody = panel.body;
				panel.removeFromParent(true);
				disposeBodiesExcept(Vector.<InspectorBody>([shortBody, tallBody, otherBody]), shownBody);
			}
		}

		private static function addEntries(body:InspectorBody, count:int):void
		{
			for (var i:int = 0; i < count; i++)
				body.addEntry(new CheckInspectorEntry("Flag " + i, function():Boolean { return true; }, function(value:Boolean):void {}));
		}

		private function testChangesOnStageAddition():void
		{
			var panel:StageChangingTabPanel = new StageChangingTabPanel();
			var firstBody:InspectorBody = createBodyWithEntry(panel);
			var secondBody:InspectorBody = createBodyWithEntry(panel);
			var replacingBody:InspectorBody = createBodyWithEntry(panel);
			panel.addTab("First", firstBody);
			panel.addTab("Second", secondBody);
			panel.tabBar.selectedIndex = 0;

			// the selected tab body replaced, then another tab selected, while the panel is added to the stage
			panel.replacedBodyOnStage = firstBody;
			panel.replacingBodyOnStage = replacingBody;
			panel.selectedIndexOnStage = 1;

			try
			{
				InspectorConfiguration.ROOT_LAYER.addChild(panel);
				Assert.isTrue(panel.body == secondBody, "Tab selected on stage addition shown");
				Assert.isNotNull(secondBody.stage, "Tab body selected on stage addition on stage");
				Assert.isNull(replacingBody.parent, "Replacing body of the unselected tab hidden");

				panel.tabBar.selectedIndex = 0;
				Assert.isTrue(panel.body == replacingBody, "Replacing body shown once its tab is selected");
			}
			finally
			{
				var shownBody:InspectorBody = panel.body;
				panel.removeFromParent(true);
				disposeBodiesExcept(Vector.<InspectorBody>([firstBody, secondBody, replacingBody]), shownBody);
			}
		}

		private static function createBodyWithEntry(panel:InspectorTabPanel):InspectorBody
		{
			var body:InspectorBody = new DefaultInspectorBody(panel);
			body.addEntry(new CheckInspectorEntry("Flag", function():Boolean { return true; }, function(value:Boolean):void {}));
			return body;
		}

		private static function disposeBodiesExcept(bodies:Vector.<InspectorBody>, shownBody:InspectorBody):void
		{
			// the panel only disposes the body it shows
			for each (var body:InspectorBody in bodies)
			{
				if (body != shownBody)
					body.dispose();
			}
		}

		private function testTabs():void
		{
			Assert.isTrue(_panel.addTab("First", _bodies[0]) == _bodies[0], "Added tab body returned");
			_panel.addTab("Second", _bodies[1]);
			_panel.height = 300;
			Assert.equalsInt(_panel.tabBar.dataProvider.length, 2, "Tabs count");
			Assert.equalsNumber(_bodies[0].width, _panel.width, 0, "Tab body width");

			// first tab selected by default, shown once on stage
			Assert.equalsInt(_panel.selectedTabIndex, 0, "First tab selected by default");
			InspectorConfiguration.ROOT_LAYER.addChild(_panel);
			Assert.isTrue(_panel.body == _bodies[0], "First tab body shown");

			// tab selection
			_panel.selectedTabIndex = 1;
			Assert.equalsInt(_panel.tabBar.selectedIndex, 1, "Tab bar selection");
			Assert.isTrue(_panel.body == _bodies[1], "Second tab body shown");
			Assert.isNotNull(_bodies[1].parent, "Second tab body displayed");
			Assert.isNull(_bodies[0].parent, "First tab body hidden");

			// selection through the tab bar
			_panel.tabBar.selectedIndex = 0;
			Assert.equalsInt(_panel.selectedTabIndex, 0, "Selection from the tab bar");
			Assert.isTrue(_panel.body == _bodies[0], "First tab body shown again");
			_panel.selectedTabIndex = 1;

			// selection before stage addition
			var otherPanel:TestTabPanel = new TestTabPanel();
			var firstBody:InspectorBody = new DefaultInspectorBody(otherPanel);
			var secondBody:InspectorBody = new DefaultInspectorBody(otherPanel);
			Assert.equalsInt(otherPanel.selectedTabIndex, -1, "No selection without tab");
			otherPanel.addTab("First", firstBody);
			otherPanel.addTab("Second", secondBody);
			otherPanel.selectedTabIndex = 1;
			InspectorConfiguration.ROOT_LAYER.addChild(otherPanel);
			Assert.isTrue(otherPanel.body == secondBody, "Tab selected before stage addition shown");
			otherPanel.removeFromParent(true);
			firstBody.dispose();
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
			var shownBody:InspectorBody = _panel.body;
			_panel.removeFromParent(true);
			disposeBodiesExcept(_bodies, shownBody);
		}
	}
}

import ch.adolio.display.ui.inspector.panel.InspectorBody;
import ch.adolio.display.ui.inspector.panel.InspectorTabPanel;
import feathers.controls.TabBar;
import starling.events.Event;

/** Tab panel exposing its tab bar to select tabs. */
class TestTabPanel extends InspectorTabPanel
{
	public function get tabBar():TabBar
	{
		return _tabBar;
	}
}

/** Tab panel replacing a tab body & selecting a tab when added to the stage. */
class StageChangingTabPanel extends TestTabPanel
{
	public var replacedBodyOnStage:InspectorBody;
	public var replacingBodyOnStage:InspectorBody;
	public var selectedIndexOnStage:int = -1;

	override protected function onAddedToStage(e:Event):void
	{
		super.onAddedToStage(e);

		if (replacedBodyOnStage)
			replaceTabBody(replacedBodyOnStage, replacingBodyOnStage);

		if (selectedIndexOnStage != -1)
			tabBar.selectedIndex = selectedIndexOnStage;
	}
}
