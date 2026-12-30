package h3d.pass;

class DefaultShadowMap extends DirShadowMap {

	var shadowMapId : Int;
	var shadowViewProjId : Int;
	var shadowColorId : Int;
	var shadowPowerId : Int;
	var shadowBiasId : Int;

	public var color : h3d.Vector;

	public function new(size=1024,?format:hxd.PixelFormat) {
		if( format != null )
			this.format = format;
		super(null);
		this.size = size;
		color = new h3d.Vector();
		mode = Dynamic;
		shadowMapId = hxsl.Globals.allocID("shadow.map");
		shadowViewProjId = hxsl.Globals.allocID("shadow.viewProj");
		shadowColorId = hxsl.Globals.allocID("shadow.color");
		shadowPowerId = hxsl.Globals.allocID("shadow.power");
		shadowBiasId = hxsl.Globals.allocID("shadow.bias");
	}

	override function draw( passes, ?sort ) {
		super.draw(passes, sort);
		syncGlobals(true);
	}

	/**
		Set the globals the lit shaders read. On a frame with no caster to draw a renderer calls this with `drawn` false
		in place of `draw`: a dynamic map comes from the texture cache, which disposes it once it is no longer drawn.
	**/
	public function syncGlobals( drawn : Bool ) {
		var valid = enabled && switch( mode ) {
		case None: false;
		case Dynamic: drawn;
		case Static, Mixed: true;
		};
		var map = valid ? dshader.shadowMap : null;
		// nothing is in the shade of a white map
		if( map == null || map.isDisposed() )
			map = h3d.mat.Texture.fromColor(0xFFFFFF);
		ctx.globals.fastSet(shadowMapId, { texture : map, channel : format == h3d.mat.Texture.nativeFormat ? hxsl.Channel.PackedFloat : hxsl.Channel.R });
		ctx.globals.fastSet(shadowViewProjId, getShadowViewProj());
		ctx.globals.fastSet(shadowColorId, color);
		ctx.globals.fastSet(shadowPowerId, power);
		ctx.globals.fastSet(shadowBiasId, bias);
	}

}