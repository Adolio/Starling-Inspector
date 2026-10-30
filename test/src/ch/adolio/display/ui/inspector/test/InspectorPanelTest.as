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
	import ch.adolio.display.ui.inspector.panel.InspectorPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;

	public class InspectorPanelTest implements ITest
	{
		public function execute():void
		{
			testClosing();
			testBodyReplacement();
		}

		private function testClosing():void
		{
			// closing keeps the panel, unless asked
			var panel:InspectorPanel = new InspectorPanel();
			InspectorConfiguration.ROOT_LAYER.addChild(panel);
			panel.close();
			Assert.isNull(panel.parent, "Panel closed");
			Assert.isFalse(panel.isDisposed, "Closing does not dispose");
			panel.dispose();

			var otherPanel:InspectorPanel = new InspectorPanel();
			InspectorConfiguration.ROOT_LAYER.addChild(otherPanel);
			otherPanel.close(true);
			Assert.isNull(otherPanel.parent, "Panel closed with disposal");
			Assert.isTrue(otherPanel.isDisposed, "Panel disposed when closed with disposal");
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
	}
}
