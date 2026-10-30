// =================================================================================================
//
//	Starling Inspector
//	Copyright (c) 2023-2026 Aurelien Da Campo (Adolio), All Rights Reserved.
//
//	This program is free software. You can redistribute and/or modify it
//	in accordance with the terms of the accompanying license agreement.
//
// =================================================================================================

package ch.adolio.display.shape
{
	import starling.display.Mesh;
	import starling.rendering.IndexData;
	import starling.rendering.VertexData;
	import starling.styles.MeshStyle;

	/**
	 * A triangle of a color, defined by its three points.
	 */
	public class TriangleShape extends Mesh
	{
		/**
		 * Creates a triangle.
		 *
		 * @param x1 The horizontal position of the first point
		 * @param y1 The vertical position of the first point
		 * @param x2 The horizontal position of the second point
		 * @param y2 The vertical position of the second point
		 * @param x3 The horizontal position of the third point
		 * @param y3 The vertical position of the third point
		 * @param color The color of the triangle
		 */
		public function TriangleShape(x1:Number, y1:Number, x2:Number, y2:Number, x3:Number, y3:Number, color:uint = 0xffffff)
		{
			// new vertices are white & opaque
			var vertexData:VertexData = new VertexData(MeshStyle.VERTEX_FORMAT, 3);
			vertexData.numVertices = 3;
			vertexData.setPoint(0, "position", x1, y1);
			vertexData.setPoint(1, "position", x2, y2);
			vertexData.setPoint(2, "position", x3, y3);

			var indexData:IndexData = new IndexData(3);
			indexData.addTriangle(0, 1, 2);

			super(vertexData, indexData);

			this.color = color;
		}
	}
}
