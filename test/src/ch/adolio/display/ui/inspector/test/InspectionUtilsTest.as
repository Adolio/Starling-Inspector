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
			testIsChildOf();
			testFormatNumber();
			testFitting();
		}

		private function testFitting():void
		{
			// fitting the height of a wide object within a wider size
			var quad:Quad = new Quad(40, 20);
			InspectionUtils.fitTo(quad, 300, 25);
			Assert.isTrue(quad.width == 50 && quad.height == 25, "Wide object fitting the height: " + quad.width + "x" + quad.height);
			quad.dispose();

			// objects without width or height have no ratio to keep: left as they are
			var flat:Sprite = createFlatSprite(false);
			InspectionUtils.scaleToHeight(flat, 20);
			Assert.isTrue(flat.width == 10 && flat.height == 0, "Object without height left as it is: " + flat.width + "x" + flat.height);
			InspectionUtils.fitTo(flat, 20, Number.POSITIVE_INFINITY);
			Assert.isTrue(flat.width == 10 && flat.height == 0, "Object without height left as it is when fitted: " + flat.width + "x" + flat.height);
			flat.dispose();

			var thin:Sprite = createFlatSprite(true);
			InspectionUtils.scaleToWidth(thin, 20);
			Assert.isTrue(thin.width == 0 && thin.height == 10, "Object without width left as it is: " + thin.width + "x" + thin.height);
			thin.dispose();
		}

		/** Creates a sprite of 10 pixels on one side & none on the other. */
		private static function createFlatSprite(withoutWidth:Boolean):Sprite
		{
			var quad:Quad = new Quad(10, 10);
			if (withoutWidth)
				quad.scaleX = 0;
			else
				quad.scaleY = 0;

			var sprite:Sprite = new Sprite();
			sprite.addChild(quad);
			return sprite;
		}

		private function testFormatNumber():void
		{
			Assert.isTrue(InspectionUtils.formatNumber(2 / 3, 2) == "0.67", "Rounded: " + InspectionUtils.formatNumber(2 / 3, 2));
			Assert.isTrue(InspectionUtils.formatNumber(2, 1) == "2", "No trailing zero: " + InspectionUtils.formatNumber(2, 1));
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
