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
	import ch.adolio.test.Assert;
	import ch.adolio.test.ITest;
	import ch.adolio.utils.InspectionUtils;
	import starling.display.Quad;
	import starling.display.Sprite;

	public class InspectionUtilsTest implements ITest
	{
		public function execute():void
		{
			testFindObjectName();
			testIsNullOrEmpty();
			testClamp();
			testIsChildOf();
		}

		private function testFindObjectName():void
		{
			var quad:Quad = new Quad(1, 1);
			Assert.isTrue(InspectionUtils.findObjectName(quad) == "[Quad]", "Unnamed display object: " + InspectionUtils.findObjectName(quad));

			quad.name = "A quad";
			Assert.isTrue(InspectionUtils.findObjectName(quad) == "A quad [Quad]", "Named display object: " + InspectionUtils.findObjectName(quad));

			Assert.isTrue(InspectionUtils.findObjectName(new Object()) == "[Object]", "Object: " + InspectionUtils.findObjectName(new Object()));
			Assert.isTrue(InspectionUtils.findObjectName(new InspectedObject()) == "[InspectedObject]", "Packaged class: " + InspectionUtils.findObjectName(new InspectedObject()));

			quad.dispose();
		}

		private function testIsNullOrEmpty():void
		{
			Assert.isTrue(InspectionUtils.isNullOrEmpty(null), "null string");
			Assert.isTrue(InspectionUtils.isNullOrEmpty(""), "Empty string");
			Assert.isFalse(InspectionUtils.isNullOrEmpty("a"), "Non-empty string");
		}

		private function testClamp():void
		{
			Assert.equalsNumber(InspectionUtils.clamp(0.5, 0, 1), 0.5, 0, "Value within the range");
			Assert.equalsNumber(InspectionUtils.clamp(5, 0, 1), 1, 0, "Value above the range");
			Assert.equalsNumber(InspectionUtils.clamp(-5, 0, 1), 0, 0, "Value below the range");
			Assert.equalsNumber(InspectionUtils.clamp(1, 0, 1), 1, 0, "Inclusive max");
			Assert.equalsNumber(InspectionUtils.clamp(0, 0, 1), 0, 0, "Inclusive min");
		}

		private function testIsChildOf():void
		{
			var root:Sprite = new Sprite();
			var child:Sprite = new Sprite();
			var grandChild:Quad = new Quad(1, 1);
			var other:Quad = new Quad(1, 1);
			root.addChild(child);
			child.addChild(grandChild);

			Assert.isTrue(InspectionUtils.isChildOf(root, child), "Direct child");
			Assert.isTrue(InspectionUtils.isChildOf(root, grandChild), "Nested child");
			Assert.isFalse(InspectionUtils.isChildOf(child, root), "Parent is not a child");
			Assert.isFalse(InspectionUtils.isChildOf(root, root), "An object is not its own child");
			Assert.isFalse(InspectionUtils.isChildOf(root, other), "Unrelated object");
			Assert.isFalse(InspectionUtils.isChildOf(grandChild, other), "Non-container parent");

			root.dispose();
			other.dispose();
		}
	}
}
