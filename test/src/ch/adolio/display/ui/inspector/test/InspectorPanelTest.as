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
	import ch.adolio.display.ui.inspector.entry.SeparatorInspectorEntry;
	import ch.adolio.display.ui.inspector.panel.DefaultInspectorBody;
	import ch.adolio.display.ui.inspector.panel.InspectorBody;
	import ch.adolio.display.ui.inspector.panel.InspectorPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;

	public class InspectorPanelTest implements ITest
	{
		public function execute():void
		{
			var panel:InspectorPanel = new InspectorPanel();
			try
			{
				testSize(panel);
				testEntries(panel);
				testStage(panel);
			}
			finally
			{
				panel.removeFromParent();
				panel.dispose();
			}

			Assert.isTrue(panel.isDisposed, "Panel disposed");

			testHeightFromContent();
			testBodyReplacement();
		}

		private function testBodyReplacement():void
		{
			var panel:InspectorPanel = new InspectorPanel();
			var defaultBody:InspectorBody = panel.body;
			var givenBody:InspectorBody = new DefaultInspectorBody(panel);
			var otherBody:InspectorBody = new DefaultInspectorBody(panel);
			DisposalProbe.watch(defaultBody);
			DisposalProbe.watch(givenBody);

			try
			{
				// the body created by the panel is disposed when replaced
				panel.body = givenBody;
				Assert.isTrue(DisposalProbe.isDisposed(defaultBody), "Default body disposed when replaced");

				// a given body is left to its owner
				panel.body = otherBody;
				Assert.isFalse(DisposalProbe.isDisposed(givenBody), "Given body not disposed when replaced");
			}
			finally
			{
				panel.removeFromParent(true);
				givenBody.dispose();
			}
		}

		private function testHeightFromContent():void
		{
			var panel:InspectorPanel = new InspectorPanel();
			try
			{
				// the height follows the entries added after the construction
				var emptyHeight:Number = panel.height;
				for (var i:int = 0; i < 5; i++)
					panel.addEntry(new CheckInspectorEntry("Flag " + i, function():Boolean { return true; }, function(value:Boolean):void {}));

				InspectorConfiguration.ROOT_LAYER.addChild(panel);
				Assert.isTrue(panel.height > emptyHeight, "Height following the entries: " + panel.height + " for " + emptyHeight + " when empty");

				// a height which is set is kept
				var setHeight:Number = panel.height + 50;
				panel.height = setHeight;
				panel.addEntry(new CheckInspectorEntry("Other flag", function():Boolean { return true; }, function(value:Boolean):void {}));
				panel.removeFromParent();
				InspectorConfiguration.ROOT_LAYER.addChild(panel);
				Assert.equalsNumber(panel.height, setHeight, 0, "Set height kept");
			}
			finally
			{
				panel.removeFromParent(true);
			}
		}

		private function testSize(panel:InspectorPanel):void
		{
			Assert.equalsNumber(panel.width, InspectorConfiguration.PANEL_DEFAULT_WIDTH, 0, "Default width");

			panel.title = "Panel";
			Assert.isTrue(panel.title == "Panel", "Title: " + panel.title);

			// minimum size
			panel.width = 10;
			Assert.equalsNumber(panel.width, 64, 0, "Minimum width");
			panel.height = 10;
			Assert.equalsNumber(panel.height, 64, 0, "Minimum height");

			panel.width = 400;
			panel.height = 300;
			Assert.equalsNumber(panel.width, 400, 0, "Width");
			Assert.equalsNumber(panel.height, 300, 0, "Height");
			Assert.equalsNumber(panel.body.width, 400, 0, "Body width");
		}

		private function testEntries(panel:InspectorPanel):void
		{
			var value:Boolean = false;
			var entry:CheckInspectorEntry = new CheckInspectorEntry("Flag",
				function():Boolean { return value; },
				function(newValue:Boolean):void { value = newValue; });

			panel.addEntry(entry);
			Assert.equalsInt(panel.body.entries.length, 1, "Entries count");
			Assert.isTrue(entry.inspector == panel, "Entry inspector");
			Assert.equalsNumber(entry.width, 400 - 2 * InspectorConfiguration.COMPONENTS_PADDING, 0, "Entry width");

			// entries follow the panel width
			panel.width = 500;
			Assert.equalsNumber(entry.width, 500 - 2 * InspectorConfiguration.COMPONENTS_PADDING, 0, "Entry width after resize");

			// refresh reads the values again
			value = true;
			panel.updateEntries();
			Assert.isTrue(entry.check.isSelected, "Entry refreshed");

			// separators are entries too
			var separator:SeparatorInspectorEntry = panel.body.addSeparatorEntry("Section");
			Assert.equalsInt(panel.body.entries.length, 2, "Entries count with separator");
			Assert.isTrue(separator.label.text == "Section", "Separator title: " + separator.label.text);

			// the previous name of the method still adds separators (called untyped, since it is deprecated)
			var previousSeparator:SeparatorInspectorEntry = panel.body["addSparatorEntry"]("Previous");
			Assert.isTrue(previousSeparator.label.text == "Previous", "Separator added with the previous name: " + previousSeparator.label.text);
			Assert.equalsInt(panel.body.entries.length, 3, "Entries count with both separators");

			// removal
			panel.removeEntries(true);
			Assert.equalsInt(panel.body.entries.length, 0, "Entries removed");
			Assert.isNull(entry.parent, "Entry removed from the body");
			Assert.isNull(separator.parent, "Separator removed from the body");
		}

		private function testStage(panel:InspectorPanel):void
		{
			InspectorConfiguration.ROOT_LAYER.addChild(panel);
			Assert.isNotNull(panel.stage, "Panel on stage");

			panel.close();
			Assert.isNull(panel.parent, "Panel closed");
			Assert.isFalse(panel.isDisposed, "Closing does not dispose");

			// closing with disposal
			var otherPanel:InspectorPanel = new InspectorPanel();
			InspectorConfiguration.ROOT_LAYER.addChild(otherPanel);
			otherPanel.close(true);
			Assert.isNull(otherPanel.parent, "Panel closed with disposal");
			Assert.isTrue(otherPanel.isDisposed, "Panel disposed when closed with disposal");
		}
	}
}
