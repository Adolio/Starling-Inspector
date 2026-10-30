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
	import ch.adolio.display.ui.inspector.panel.InspectorTabPanel;
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;

	/**
	 * Ownership of the tab bodies, disposed by their panel.
	 */
	public class InspectorTabPanelTest implements ITest
	{
		public function execute():void
		{
			testBodiesReplacement();
			testDisposal();
		}

		private function testBodiesReplacement():void
		{
			var panel:InspectorTabPanel = new InspectorTabPanel();
			var bodies:Vector.<InspectorBody> = new Vector.<InspectorBody>();
			for (var i:int = 0; i < 4; i++)
				bodies.push(new DefaultInspectorBody(panel));

			panel.addTab("First", bodies[0]);
			panel.addTab("Second", bodies[1]);
			panel.selectedTabIndex = 1;
			InspectorConfiguration.ROOT_LAYER.addChild(panel);

			try
			{
				// replacing the selected tab body disposes it
				DisposalProbe.watch(bodies[1]);
				panel.replaceTabBody(bodies[1], bodies[2]);
				Assert.isTrue(DisposalProbe.isDisposed(bodies[1]), "Replaced body of the selected tab disposed");

				// replacing another tab body disposes it
				DisposalProbe.watch(bodies[0]);
				panel.replaceTabBody(bodies[0], bodies[3]);
				Assert.isTrue(DisposalProbe.isDisposed(bodies[0]), "Replaced body of another tab disposed");
			}
			finally
			{
				panel.removeFromParent(true);
			}
		}

		private function testDisposal():void
		{
			var panel:InspectorTabPanel = new InspectorTabPanel();
			var firstBody:InspectorBody = new DefaultInspectorBody(panel);
			var secondBody:InspectorBody = new DefaultInspectorBody(panel);
			panel.addTab("First", firstBody);
			panel.addTab("Second", secondBody);
			panel.selectedTabIndex = 1;
			InspectorConfiguration.ROOT_LAYER.addChild(panel);

			// the panel disposes all its tab bodies, shown or not
			DisposalProbe.watch(firstBody);
			DisposalProbe.watch(secondBody);
			panel.removeFromParent(true);
			Assert.isTrue(DisposalProbe.isDisposed(firstBody), "Hidden tab body disposed with the panel");
			Assert.isTrue(DisposalProbe.isDisposed(secondBody), "Shown tab body disposed with the panel");
		}
	}
}
