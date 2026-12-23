package 
{
	import flash.net.navigateToURL;
	import flash.net.URLRequest;
	import flash.utils.getTimer;
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.display.Shape;
	import flash.display.SimpleButton;
	import flash.media.Sound;
	import flash.media.SoundChannel;
	import flash.media.SoundTransform;
	import flash.system.Capabilities;
	import flash.system.System;
	import flash.utils.ByteArray;
	import jiglib.geometry.JBox;
	import jiglib.math.JMath3D;
	import jiglib.math.JNumber3D;
	import jiglib.plugin.papervision3d.Pv3dMesh;
	import org.papervision3d.core.effects.BitmapColorEffect;
	import org.papervision3d.core.proto.MaterialObject3D;
	import org.papervision3d.materials.ColorMaterial;
	import org.papervision3d.materials.MovieAssetMaterial;
	import org.papervision3d.materials.special.CompositeMaterial;
	import org.papervision3d.materials.utils.MaterialsList;
	import org.papervision3d.objects.DisplayObject3D;
	import org.papervision3d.objects.primitives.Cube;
	import org.papervision3d.objects.primitives.Plane;
	import org.papervision3d.view.BasicView;
	
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.display.Sprite;
	import flash.display.MovieClip;
	import org.papervision3d.materials.MovieMaterial;
	import flash.geom.Vector3D;
	import flash.text.AntiAliasType;
    import flash.text.TextField;
    import flash.text.TextFieldAutoSize;
    import flash.text.TextFormat;
	
	import jiglib.plugin.papervision3d.Papervision3DPhysics;
	import jiglib.physics.RigidBody;
	
	//debug
	//import Stats;
	
	import mochi.as3.*;
	
	/**
	 * ...
	 * @author Rinesh
	 */
	public class Main extends BasicView
	{
		//Mochi
		private var mochiads_game_id:String = "c2fbdb950f880390";
		
		//Inner and outer circle
		private var m_currentCircle:DisplayObject3D;
		private var m_outerCircle:DisplayObject3D;
		private var pawnContainer:DisplayObject3D;
		
		private var m_levelCircle:Sprite = new Sprite();
		//Physics
		private var m_physics:Papervision3DPhysics;
		private var m_phyCenter:RigidBody;
		private var m_phySphere:RigidBody;
		private var m_phyPawn:Array;
		
		private var m_dist:Number;
		private var m_rotation:Number;
		private var m_radius:Number;
		private var m_timerRotation:Number;
		private var m_level:Number;
		private var m_target:Number;
		private var m_pointer:Number;
		private var m_score:Number;
		private var m_prevScore:Number;
		private var m_prevScoreText:Number;
		private var m_updatedScore:Number;
		
		private var m_pressed:Boolean;
		private var m_gameOver:Boolean;
		private var m_red:Boolean;
		private var m_state:Number;
		//text
		private var txtScore:TextField;
		private var txtLevel:TextField;
		private var txtTarget:TextField;
		private var txtUp:Array;
		private var txtLevelUp:Plane;
		private var txtGameOver:Plane;
		private var txtTargetMissed:Plane;
		private var upPointer:Number;
		
		//button
		//sound
		private var m_btnPlay:MovieClip;
		private var m_btnSound:MovieClip;
		//help
		//button
		private var mc_Help:MovieClip;
		private var m_btnHelp:MovieClip;
		private var m_btnRgames:MovieClip;
		private var m_rgamesURL:URLRequest = new URLRequest("http://games.rinesh.in");
				
		private var m_startTime:int;
		//private var m_startTime:int;
		
		//sound		
		private var m_soundPaused:Boolean = false;
		//[Embed(source = '../assets/arploop.mp3')]
		[Embed(source = '../assets/cyclicBGM.mp3')]
		private static var MusicBG:Class;
		private var m_bgMusic:Sound;
		private var m_bgMusicChannel:SoundChannel;
		private var m_soundPosition:Number;
		
		[Embed(source = '../assets/cubepop.mp3')]
		private static var SFXCubePop:Class;
		private var m_cubePopSFX:Sound;
		
		[Embed(source = '../assets/ScorePoints.mp3')]
		private static var SFXScorePoints:Class;
		private var m_scorePointsSFX:Sound;
		
		[Embed(source = '../assets/levelup.mp3')]
		private static var SFXlevelup:Class;
		private var m_levelupSFX:Sound;
		
		[Embed(source = '../assets/GameOver.mp3')]
		private static var SFXGameOver:Class;
		private var m_GameOverSFX:Sound;
		
		//Assets
		[Embed(source='../assets/rgames.jpg')]
		private static var RgamesLogo:Class;
		
		[Embed(source='../assets/rgames_small.jpg')]
		private static var RgamesLogo_small:Class;
		
		[Embed(source='../assets/cyclic_logo.jpg')]
		private static var CyclicLogo:Class;
		
		//[Embed(source="assets/cicle.dae", mimeType="application/octet-stream")] 
		[Embed(source='../assets/cyclicBG.jpg')]
		private static var CyclicBG:Class;
		
		[Embed(source='../assets/cyclic_header.jpg')]
		private static var CyclicHeader:Class;
		
		[Embed(source='../assets/SpeakerOn_50.png')]
		private static var SoundPlaying:Class;
		
		[Embed(source='../assets/SpeakerMute_50.png')]
		private static var SoundPaused:Class;
		
		[Embed(source='../assets/cyclic_help.jpg')]
		private static var HelpImage:Class;
		
		[Embed(source='../assets/Info_50.png')]
		private static var Help:Class;
		
		[Embed(source='../assets/button_40_play.png')]
		private static var ButtonContinue:Class;
		
		[Embed(source = '../assets/Button_PlayAgain_40.png')]
		private static var ButtonAgain:Class;
		private var m_btnPlayAgain:MovieClip;
		
		public function Main():void 
		{
			super(730, 730, true);// , true);
			
			stage.addEventListener(MouseEvent.MOUSE_UP, released);
			stage.addEventListener(MouseEvent.MOUSE_DOWN, press);
			stage.addEventListener(Event.MOUSE_LEAVE, out);

			//addChild(new Stats());
			SWFProfiler.init(stage, this);
			//renderer.clipping = new FrustumClipping(FrustumClipping.ALL);
			camera.focus = 200;
			camera.zoom = 8.2;
			camera.culled = true;
			m_dist = 3;
			m_rotation = 90;
			m_timerRotation = 0;
			m_gameOver = false;
			m_pressed = false;
			
			m_level = 1;
			m_target = m_level;
			m_pointer = 0;
			m_score = 0;
			m_prevScore = 0;
			m_prevScoreText = 0;
			m_updatedScore = 0;
			
			m_state = 0;
			
			CreateMochiAdsScreen();
			
			//CreateRgamesLogoScreen();
			//m_startTime = getTimer();
			//startRendering();
			mochi.as3.MochiServices.connect(mochiads_game_id, root, onConnectError);
			MochiBot.track(this, "f511fecc");
		}
		
		private function CreateMochiAdsScreen():void
		{
			var MochiAdsScreen:MovieClip = new MovieClip();
			addChild(MochiAdsScreen);
			
			var myOptions:Object = {
				id: "c2fbdb950f880390",
				res: "730x730",
				clip: MochiAdsScreen,
				ad_started: function ():void {  },
				ad_finished: function ():void { CreateRgamesLogoScreen();
												m_startTime = getTimer();
												startRendering();			
											  }
				}


			MochiAd.showPreGameAd( myOptions );
			
			
		}

		public function onConnectError(status:String):void {
			trace("Mochi Connection error"+status);
		}


		private function CreateRgamesLogoScreen():void
		{
			var backgroundBitmap:Bitmap = new RgamesLogo();
			addChildAt(backgroundBitmap, 0);

		}
		
		private function CreateCyclicLogoScreen():void
		{
			var backgroundBitmap:Bitmap = new CyclicLogo();
			addChildAt(backgroundBitmap, 0);
			
		}
		
		private function CreateGameOverScreen():void
		{
			if (txtGameOver)
			{
				txtGameOver.visible = true;
				txtTargetMissed.visible = true;
				return;
			}
			txtGameOver = createPlane(300, 500, "GAME OVER",new TextFormat("Arial",38,0x000000));
			//txtHelp.x = stage.width / 2; txtHelp.y = stage.height/2;
			txtGameOver.x = 30;
			txtGameOver.y = -100;
			txtGameOver.z = -50;
			
			txtTargetMissed = createPlane(300, 500, "Target missed by ",new TextFormat("Arial",20,0x000000));
			//txtHelp.x = stage.width / 2; txtHelp.y = stage.height/2;
			txtTargetMissed.x = 50;
			txtTargetMissed.y = -150;
			txtTargetMissed.z = -50;
			
		}
		
		private function CreateHelpScreen():void
		{
			mc_Help = new MovieClip();

			
			var backgroundBitmap:Bitmap = new HelpImage();
			mc_Help.addChildAt(backgroundBitmap, 0);
			addChild(mc_Help);
			
			mc_Help.y = 74;
			
			//var txtPlay:TextField = new TextField();
			//txtPlay.htmlText = "<b>PLAY</b>";
			//txtPlay.setTextFormat(new TextFormat("Arial",28,0x000000));
			//txtPlay.selectable = false;
			m_btnPlay = new MovieClip();
			
			backgroundBitmap = new ButtonContinue();
			m_btnPlay.addChildAt(backgroundBitmap, 0);
			
			//m_btnPlay.addChild(txtPlay);
			//txtPlay.x = m_btnPlay.width / 2; txtPlay.y = m_btnPlay.height / 2;
			
			m_btnPlay.buttonMode = true;
			m_btnPlay.useHandCursor = true;
			m_btnPlay.addEventListener(MouseEvent.CLICK, StartGame);
			
			mc_Help.addChild(m_btnPlay);
			m_btnPlay.x = mc_Help.width / 2 - m_btnPlay.width/2; m_btnPlay.y = mc_Help.height;
		}
		
		private function Init():void
		{
			pawnContainer = new DisplayObject3D("Pawn Container");
			scene.addChild(pawnContainer);
				  
			m_physics = new Papervision3DPhysics(scene, 1);
			m_physics.engine.setGravity(new Vector3D(0, 0, 0));
				  
			createCenter();
			createSphere();
			createPawns();
			createTimer();
						
			var square1:Sprite = new Sprite();
			addChildAt(square1,1);
			//square.width = 100;// stage.width; 
			//square.height = 100; //stage.height;
			square1.graphics.lineStyle(3,0x0000FF,0.0);
			square1.graphics.beginFill(0x0000FF, 0);
			square1.graphics.drawCircle(square1.width/2,square1.height/2,27);
			square1.graphics.endFill();
			square1.x = stage.stageWidth/2;
			square1.y = stage.stageHeight / 2;
			
			m_levelCircle = new Sprite();
			m_levelCircle = Sprite(addChildAt(m_levelCircle,2));
			//square.width = 100;// stage.width; 
			//square.height = 100; //stage.height;
			m_red = true;
			m_levelCircle.graphics.lineStyle(3,0xff0000,0.2);
			m_levelCircle.graphics.beginFill(0x0000FF, 0);
			m_radius = 53;
			m_levelCircle.graphics.drawCircle(m_levelCircle.width/2,m_levelCircle.height/2,m_radius);
			m_levelCircle.graphics.endFill();
			m_levelCircle.x = stage.stageWidth/2;
			m_levelCircle.y = stage.stageHeight / 2;
			
			//text
			upPointer = 0;
			txtUp = new Array();
			txtUp.length = 1;
			for (var i:Number=0; i < txtUp.length ;i++)
			{
				txtUp[i] = Plane(createPlane(40, 30, "+3")); 
				txtUp[i].y = 150;
				txtUp[i].z = 0;
				txtUp[i].visible = false;
			}
			
			txtLevelUp = createPlane(50, 50, "Level Up");
			txtLevelUp.y = 25;
			txtLevelUp.z = -10;
			txtLevelUp.visible = false;
			
			var backgroundBitmap:Bitmap = new CyclicBG();
			addChildAt(backgroundBitmap, 0);
			
			var mc:MovieClip = new MovieClip();
			backgroundBitmap = new CyclicHeader();
			mc.addChildAt(backgroundBitmap, 0);
			
			txtLevel = createText(100, 100, "<b>1<\b>");
			txtLevel.x = 95; txtLevel.y = 42;
			mc.addChild(txtLevel);
			
			txtScore = createText(100, 100, "<b>0<\b>");
			txtScore.x = 360; txtScore.y = 42;
			mc.addChild(txtScore);
			
			txtTarget = createText(100, 100, "<b>1<\b>");
			txtTarget.x = 635; txtTarget.y = 42;
			mc.addChild(txtTarget);
			addChild(mc);
			
			m_bgMusic = new MusicBG() as Sound;
			m_bgMusicChannel = PlayMusic(m_bgMusic);
		
			m_cubePopSFX = new SFXCubePop() as Sound;
			m_scorePointsSFX = new SFXScorePoints() as Sound;
			m_levelupSFX = new SFXlevelup() as Sound;
			m_GameOverSFX = new SFXGameOver() as Sound;
			
			m_physics.step();
			
			CreateSoundButton();
			CreateHelpButton();
			CreateRgamesButton();
			//CreateGameOverScreen();
		}
		
		public function StartGame(e:MouseEvent):void
		{
			//m_btnPlay.removeEventListener(MouseEvent.CLICK, StartGame);
			//removeChild(m_btnPlay);
			m_btnPlay.visible = false;
			trace("Clicked");
		  	m_state = 3;
			mc_Help.visible = false;
			m_physics.reset();
		}
		
		private function CreatePlayAgainButton():void
		{
			if (!m_btnPlayAgain)
			{
				m_btnPlayAgain = new MovieClip();
				var backgroundBitmap:Bitmap = new ButtonAgain();
				m_btnPlayAgain.addChildAt(backgroundBitmap, 0);
				addChild(m_btnPlayAgain);
				m_btnPlayAgain.buttonMode = true;
				m_btnPlayAgain.useHandCursor = true;
				m_btnPlayAgain.addEventListener(MouseEvent.CLICK, Replay);
			
				m_btnPlayAgain.x = stage.width / 2 - m_btnPlayAgain.width/2; m_btnPlayAgain.y = stage.height-300;
			}
			m_btnPlayAgain.visible = true;
			
    	}
		
		public function Replay(e:MouseEvent):void
		{
			mochi.as3.MochiEvents.startPlay();
			m_btnPlayAgain.visible = false;
			txtGameOver.visible = false;
			txtTargetMissed.visible = false;
			m_btnHelp.visible = true;
			m_gameOver = false;
			m_state--;
			m_phyCenter.rotationZ = 90;
			m_phySphere.moveTo(new Vector3D(m_dist * 10 , 0, 0));
			
			var i:Number;
			var j:Number;
			for (i= 0 ; i < m_phyPawn.length; i++)
			{
				var rand:Number = Math.random();
				//trace("Random" + (rand * 360)*(Math.PI/180));
                m_phyPawn[i].x = Math.cos( (rand *  360)*(Math.PI/180) ) * (Math.random() * 500+150);
				m_phyPawn[i].y = Math.sin( (rand *  360)*(Math.PI/180) ) * (Math.random() * 500+150);
				//trace("X=" + m_pawn[i].x+" Y="+m_pawn[i].y +" Z="+m_pawn[i].z);
				var vec:Array =  new Array();
				vec[0] = 0 - m_phyPawn[i].x;
				vec[1] = 0 - m_phyPawn[i].y;
				var len:Number = Math.sqrt( (vec[0] * vec[0]) + (vec[1] * vec[1]) );
				//Normalise
				vec[0] /= len;
				vec[1] /= len;
				m_phyPawn[i].setAngVel(new Vector3D(0, 0, 10));
				m_phyPawn[i].rotVelocityDamping = new Vector3D(1, 1, 1);
				m_phyPawn[i].setVelocity( new Vector3D( vec[0] * 25, vec[1] * 25, 0) );
				m_phyPawn[i].linVelocityDamping = new Vector3D(1, 1, 1);
			}
    		pawnContainer.rotationZ = 90;
			
			m_dist = 3;
			m_rotation = 90;
			m_timerRotation = 0;
			m_gameOver = false;
			m_pressed = false;
			
			m_level = 1;
			m_target = m_level;
			m_pointer = 0;
			m_score = 0;
			m_prevScore = 0;
			m_prevScoreText = 0;
			m_updatedScore = 0;
			
			m_red = true;
			m_levelCircle.graphics.clear();
			m_levelCircle.graphics.lineStyle(3,0xff0000,0.2);
			m_levelCircle.graphics.beginFill(0x0000FF, 0);
			m_radius = 53;
			m_levelCircle.graphics.drawCircle(m_levelCircle.width/2,m_levelCircle.height/2,m_radius);
			m_levelCircle.graphics.endFill();
			m_levelCircle.x = stage.stageWidth/2;
			m_levelCircle.y = stage.stageHeight / 2;
			
			changeTextField(txtLevel, 100, 100, m_level.toString()  , new TextFormat("Arial", 18, 0x000000));
			changeTextField(txtScore, 100, 100, m_score.toString()  , new TextFormat("Arial", 18, 0x000000));
			changeTextField(txtTarget, 100, 100, m_target.toString()  , new TextFormat("Arial", 18, 0x000000));
			
						//reset pawnCointainer
			for (i= 0 ; i < m_level; i++)
			{
				pawnContainer.getChildByName('cube' + i).material.fillColor = 0xff00ff;
				pawnContainer.getChildByName('cube' + i).material.fillAlpha = 0.2;
			}
			for (i= m_level ; i < 30; i++)
			{
				pawnContainer.getChildByName('cube' + i).material.fillColor = 0x666666;
				pawnContainer.getChildByName('cube' + i).material.fillAlpha = 0.2;
			}
		}
		
		private function CreateSoundButton():void
		{
			m_btnSound = new MovieClip();
			m_btnSound.buttonMode = true;
			m_btnSound.useHandCursor = true;
			//m_btnSound.label = "Play"
			m_btnSound.addEventListener(MouseEvent.CLICK, SoundOnOff);
						
			var backgroundBitmap:Bitmap  = new SoundPaused();
			m_btnSound.addChildAt(backgroundBitmap, 0);
			backgroundBitmap  = new SoundPlaying();
			m_btnSound.addChildAt(backgroundBitmap, 1);
			//m_btnPlay.buttonMode = true;
			//m_btnPlay.addEventListener(MouseEvent.CLICK, StartGame);
			
			addChild(m_btnSound);
			
			m_btnSound.getChildAt(0).visible = false;
			m_btnSound.x = stage.width - 50; m_btnSound.y = stage.height - 50;
		}
		
		public function SoundOnOff(e:MouseEvent):void
		{
			trace("Sound Clicked: "+m_bgMusicChannel.soundTransform.volume.toString());
			if (m_btnSound.getChildAt(1).visible)
			{
			   m_btnSound.getChildAt(1).visible = false;
			   m_btnSound.getChildAt(0).visible = true;
			   m_soundPosition = m_bgMusicChannel.position;
			   m_bgMusicChannel.stop();
			   m_soundPaused = true;
			}
			else
			{
				m_btnSound.getChildAt(1).visible = true;
				m_btnSound.getChildAt(0).visible = false;
				m_bgMusicChannel = PlayMusic(m_bgMusic, m_soundPosition);
				m_soundPaused = false;
			}
		}
		
		private function PlayMusic(sound:Sound,position:Number=0):SoundChannel
		{
			var myChannel:SoundChannel = new SoundChannel();
			var myTransform:SoundTransform = new SoundTransform();
			var lastPosition:Number = 0;
			myChannel = sound.play(position, 999);
			
			// adjust volume 
			myTransform.volume = 1; 	
			myChannel.soundTransform = myTransform;
			
			return myChannel;
			//myChannel.addEventListener(Event.SOUND_COMPLETE, OnSoundComplete);			
		}
		
		private function PlaySFX(sound:Sound):void
		{
			if (m_soundPaused)
			  return;
			var myChannel:SoundChannel = new SoundChannel();
			var myTransform:SoundTransform = new SoundTransform();
			var lastPosition:Number = 0;
			myChannel = sound.play();
			
			// adjust volume 
			myTransform.volume = 1; 	
			myChannel.soundTransform = myTransform;
			
		
		}
		
		//private function OnSoundComplete(e:Event):void
		//{
			//
		//}
		
		private function CreateHelpButton():void
		{
			var backgroundBitmap:Bitmap  = new Help();
			
			m_btnHelp = new MovieClip();
			m_btnHelp.buttonMode = true;
			m_btnHelp.useHandCursor = true;
    		m_btnHelp.addEventListener(MouseEvent.CLICK, Displayhelp);
						
			m_btnHelp.addChild(backgroundBitmap);
			addChild(m_btnHelp);
			
			m_btnHelp.x = 10; m_btnHelp.y = stage.stageHeight - 50;
		}
		
		public function Displayhelp(e:MouseEvent):void
		{
			if (m_state == 2)
				return;
				
			m_state = 2;
			CreateHelpScreen();
		}
		
		private function CreateRgamesButton():void
		{
			var backgroundBitmap:Bitmap  = new RgamesLogo_small();
			
			m_btnRgames = new MovieClip();
			m_btnRgames.buttonMode = true;
			m_btnRgames.useHandCursor = true;
    		m_btnRgames.addEventListener(MouseEvent.CLICK, GotoRgames);
			
			m_btnRgames.addChild(backgroundBitmap);
			addChild(m_btnRgames);
			
			m_btnRgames.x = stage.stageWidth - 50 ; //m_btnRgames.y = 10;// stage.stageHeight - 50;
		}
		 
		public function GotoRgames(e:MouseEvent):void
		{
		    navigateToURL(m_rgamesURL, "_blank");
		}
		
		private function press(e:MouseEvent):void
        {
			if(!m_gameOver)
				 m_pressed = true;
		}
			  
			  
		private function released(e:MouseEvent):void
        {
			//trace("Released");
			m_pressed = false;
		}
			  
		private function out(e:Event):void
        {
				  //trace("Released");
				  m_pressed = false;
		}
			  
		private function createCenter():void
		{
			var c:Cube = new Cube(createColorMat(0x00ff00), 16, 0, 16, 1, 1, 0);
			scene.addChild(c);
			m_phyCenter = new JBox(new Pv3dMesh(c),5,5,5);
			m_physics.addBody(m_phyCenter);
			//m_phyCenter = m_physics.createCube(createColorMat(0x00ff00), 15, 15, 15, 1, 1, 1);
			m_phyCenter.rotationZ = 90;
			/*
				   * Vertex - X:5 Y: -5 Z: 5
					 Vertex - X:5 Y: 5 Z: 5
					 Vertex - X:-5 Y: -5 Z: 5
					 Vertex - X:-5 Y: 5 Z: 5
					 Vertex - X:-5 Y: -5 Z: -5
					 Vertex - X:-5 Y: 5 Z: -5
					 Vertex - X:5 Y: -5 Z: -5
					 Vertex - X:5 Y: 5 Z: -5
			* */
				  var primitive:Cube = Cube(m_physics.getMesh(m_phyCenter));
					
				  primitive.geometry.vertices[1].x = 10;
				  primitive.geometry.vertices[1].y = 0;
				  
				  primitive.geometry.vertices[0].x = 10;
				  primitive.geometry.vertices[0].y = 0;
				  
				  primitive.geometry.vertices[7].x = 10;
				  primitive.geometry.vertices[7].y = 0;
				  
				  primitive.geometry.vertices[6].x = 10;
				  primitive.geometry.vertices[6].y = 0;
		}
		
		private function createSphere():void
		{
			m_phySphere = m_physics.createSphere(createColorMat(0xff0000).getMaterialByName("all"), 7);
			m_phySphere.linVelocityDamping = new Vector3D(1,1,1);
			m_phySphere.rotVelocityDamping = new Vector3D();
			m_phySphere.moveTo(new Vector3D(m_dist * 10 , 0, 0));
		}
		
		private function createPawns():void
        {
				  m_phyPawn = new Array();
				  m_phyPawn.length = 50;
				  
				  var i:Number;
				  var j:Number;
				  for (i= 0 ; i < m_phyPawn.length; i++)
				  {
					  m_phyPawn[i] = m_physics.createCube(createColorMat(Math.random() * 0xffffff), 5, 0, 5, 1, 1, 0);
					 					  
					  var rand:Number = Math.random();
					  //trace("Random" + (rand * 360)*(Math.PI/180));
                      m_phyPawn[i].x = Math.cos( (rand *  360)*(Math.PI/180) ) * (Math.random() * 500+150);
					  m_phyPawn[i].y = Math.sin( (rand *  360)*(Math.PI/180) ) * (Math.random() * 500+150);
					  //trace("X=" + m_pawn[i].x+" Y="+m_pawn[i].y +" Z="+m_pawn[i].z);
					  var vec:Array =  new Array();
					  vec[0] = 0 - m_phyPawn[i].x;
					  vec[1] = 0 - m_phyPawn[i].y;
					  var len:Number = Math.sqrt( (vec[0] * vec[0]) + (vec[1] * vec[1]) );
					   //Normalise
					  vec[0] /= len;
					  vec[1] /= len;
					  m_phyPawn[i].setAngVel(new Vector3D(0, 0, 10));
					  m_phyPawn[i].rotVelocityDamping = new Vector3D(1, 1, 1);
					  m_phyPawn[i].setVelocity( new Vector3D( vec[0] * 25, vec[1] * 25, 0) );
					  m_phyPawn[i].linVelocityDamping = new Vector3D(1, 1, 1);
					  
					  m_phyCenter.nonCollidables.push(m_phyPawn[i]);
					  m_phySphere.nonCollidables.push(m_phyPawn[i]);
					  
				  }
				  
				  	  //var cube:Cube = m_physics.getMesh(m_phyCenter) as Cube;
					  //var blur:BlurFilter = new BlurFilter();
					  //cube.filters=[blur];

				  for (i= 0 ; i < m_phyPawn.length; i++)
				  {
				      for(j = 0 ; j < m_phyPawn.length; j++)
				      {
						  
						if (i == j)
						  continue;
						m_phyPawn[i].nonCollidables.push(m_phyPawn[j]);
					  }
				  }
		}
		
		private function createTimer():void
		{
			pawnContainer = new DisplayObject3D("Pawn Container");
			scene.addChild(pawnContainer);
			pawnContainer.rotationZ = 90;
			var i:Number;
			var prevX:Number = 30;
			
			var mat1:ColorMaterial;
			var matList1:MaterialsList;
			var pawn:Cube;
			for (i= 0 ; i < m_level; i++)
			{
				mat1 = new ColorMaterial(0xff00ff,0.2);
				matList1 = new MaterialsList();
				matList1.addMaterial(mat1,"all")
					  
				pawn = new Cube(matList1, 5, 5 , 5, 1, 1, 0);
				pawnContainer.addChild(pawn, 'cube' + i);
				prevX += 6;
				pawn.x = prevX;
			}
			for (i= m_level ; i < 30; i++)
			{
				mat1 = new ColorMaterial(0x666666,0.2);
				matList1 = new MaterialsList();
				matList1.addMaterial(mat1,"all")
					  
				pawn = new Cube(matList1, 5, 5 , 5, 1, 1, 0);
				pawnContainer.addChild(pawn, 'cube' + i);
				prevX += 6;
				pawn.x = prevX;
			}
		}
		private function createColorMat(color:Number):MaterialsList
		{
			var colmaterial:ColorMaterial = new ColorMaterial(color);
            var compmaterial:CompositeMaterial = new CompositeMaterial();
            compmaterial.addMaterial(colmaterial);
            var materiallist:MaterialsList = new MaterialsList();
            materiallist.addMaterial(colmaterial, "all");
			
			return materiallist;
		}
		
		private function UpdateController():void
		{
			if (m_pressed)
			{
				if (m_dist < 10)
				{
					m_dist += 0.3; 
				}
			}
			else
			{
				if (m_dist > 3)
				{
					m_dist -= 0.5;
				}
				else
				{
					m_dist = 3;  
				}
			}
			
			m_phyCenter.rotationZ -= 10;
			var next:Vector3D = new Vector3D();
			var angle:Number;
			m_rotation -= 10;
			angle = m_rotation;
			angle %= 360;
			angle *= (Math.PI / 180);
			
			next.x = 10 * m_dist * Math.cos(angle); next.y = 10 * m_dist * Math.sin(angle);
			//trace("Pos: " + next.toString());
			m_phySphere.moveTo(next);
		}
		
		private function UpdateGame():void
		{
			if (!m_gameOver )
			{
				var controller:DisplayObject3D;
				var pawn:DisplayObject3D;
								
				for (var i:Number = 0 ; i < m_phyPawn.length; i++)
				{
					//trace("Speed of "+i+ " :" + m_phyPawn[i].getVelocity(m_phyPawn[i].getTransform().position).toString());
					pawn = m_physics.getMesh(m_phyPawn[i]);
						
					//Visibility
					//if (!pawn.visible)
					//{
							//var dist:Vector3D = new Vector3D();
							//dist.x = m_phyCenter.x - m_phyPawn[i].x;
							//dist.y = m_phyCenter.y - m_phyPawn[i].y;
							//
							//var len:Number = Math.sqrt((dist.x * dist.x) + (dist.y * dist.y));
							//if ( dist.length < 1000/m_level)
							//{
								//pawn.visible = true;
							//}
					//}
					
					controller = m_physics.getMesh(m_phySphere);	  
					//intersect
					if (m_phySphere.hitTestObject3D(m_phyPawn[i]))
					{
						//controller.material = pawn[i].material;
						//pawn.visible = false;
						PlacePawnRandom(m_phyPawn[i]);
						PlaySFX(m_cubePopSFX);
					    
						//trace("Hit Pawn"+m_pawn[i]);
					}
					
					controller = m_physics.getMesh(m_phyCenter);
					if (m_phyCenter.hitTestObject3D(m_phyPawn[i]))
					{
						controller.material = pawn.material;
						if (m_target > 0)
						{
							m_target--;
						    changeTextField(txtTarget, 100, 100, m_target.toString() , new TextFormat("Arial", 18, 0x000000));
						}
						
						if (m_pointer < m_level)
						{
						  pawnContainer.getChildByName("cube" + m_pointer).material = pawn.material;
						  m_pointer++;
						  m_score++;
						} 
						else
						{
							m_score += m_level; // bonus
						}
						//pawn.visible = false;
						PlacePawnRandom(m_phyPawn[i]);
						//trace("Hit Pawn"+m_pawn[i]);
					}
				}
			}
		}
		
		private function UpdateText():void
		{
			if (txtLevelUp.visible)
			{
				txtLevelUp.z -= 10; 
			}
			if (txtLevelUp.z < -400)
			{
				txtLevelUp.z = -10;
				txtLevelUp.y += 6;
				txtLevelUp.visible = false;
			}
			
			for (var i:Number = 0; i < txtUp.length;i++ )
			{
				if (txtUp[i].visible)
				{
					txtUp[i].z -= 10; 
				}
				if (txtUp[i].z < -300)
				{
					//trace("Score : "+m_score+",Prev : "+m_prevScore+",Updated"+);
					txtUp[i].z = -10; 
					m_prevScoreText = m_prevScoreText + m_updatedScore;
					changeTextField(txtScore, 100, 100, "" + m_prevScoreText + "" , new TextFormat("Arial", 18, 0x000000));//100, 100, "0",new TextFormat("Arial",18,0x000000)
					
					txtUp[i].visible = false;
				}
			}
		}
		
		private function UpdateTimer():void
		{
			var i:Number;

			if (m_red && m_target <=0)
			{
				m_red = false;
    			m_levelCircle.graphics.clear();
				m_levelCircle.graphics.lineStyle(3,0x00ff00,0.2);
				m_levelCircle.graphics.beginFill(0x0000FF, 0);
				//m_radius += 8.3;
				m_levelCircle.graphics.drawCircle(m_levelCircle.width/2,m_levelCircle.height/2,m_radius);
				m_levelCircle.graphics.endFill();
				m_levelCircle.x = stage.stageWidth/2;
				m_levelCircle.y = stage.stageHeight/2;
			}
			
			if ((m_rotation % 360) == 0)
			{
				//trace("Roataion"+pawnContainer.rotationZ);
				m_timerRotation += 30;
				pawnContainer.rotationZ -= 30;
				
				//score + text
				
    			m_updatedScore = m_score - m_prevScore;
				m_prevScore = m_score;
				
				if (m_updatedScore > 0)
				{
					if (m_pointer < m_level)
						changeText(txtUp[upPointer], 30, 30, " +" + m_updatedScore.toString() + "");
					else
					    changeText(txtUp[upPointer], 30, 30, "  +" + m_updatedScore.toString() + " Bonus");
						
					PlaySFX(m_scorePointsSFX);
			
					txtUp[upPointer].visible = true;
					txtUp[upPointer].z = -10;
					upPointer++;
					if (upPointer >= txtUp.length)
     				  upPointer = 0;
				}	 
				
				//needle update
				if (m_timerRotation%360 == 0)
				{
				   if (!m_gameOver && m_level > 29 || m_pointer < m_level)
				   {
					 mochi.as3.MochiEvents.trackEvent('Level reached', m_level);  
					 mochi.as3.MochiEvents.trackEvent('Missed target',m_target);
					 mochi.as3.MochiEvents.endPlay();
					 PlaySFX(m_GameOverSFX);
				     m_gameOver = true;
					 m_btnHelp.visible = false;
					 m_state++; 
					 pawnContainer.rotationZ = 90;
					 renderer.renderScene(scene, camera, viewport);
					 CreatePlayAgainButton(); //comment for play again btn
					 trace("Game Over- Score" + m_score);
					 CreateGameOverScreen();
					 changeText(txtTargetMissed, 100, 100, "Target missed by " + m_target.toString(),new TextFormat("Arial",20,0x000000));
					 return;
				   }	 
				   m_level += 1;
				   m_target = m_level;
				   txtLevelUp.visible = true;
				   
				   changeTextField(txtLevel, 100, 100, m_level.toString()  , new TextFormat("Arial", 18, 0x000000));
				   changeTextField(txtTarget, 100, 100, m_target.toString()  , new TextFormat("Arial", 18, 0x000000));
				   PlaySFX(m_levelupSFX);
			       
				   //reset pawnCointainer
				   for (i= 0 ; i < m_level; i++)
				   {
						pawnContainer.getChildByName('cube' + i).material.fillColor = 0xff00ff;
						pawnContainer.getChildByName('cube' + i).material.fillAlpha = 0.2;
				   }
				   for (i= m_level ; i < 30; i++)
				   {
						pawnContainer.getChildByName('cube' + i).material.fillColor = 0x666666;
						pawnContainer.getChildByName('cube' + i).material.fillAlpha = 0.2;
				   }
				   m_pointer = 0;
				   
				   // draw
				   m_red = true;
				   m_levelCircle.graphics.clear()
				   m_levelCircle.graphics.lineStyle(3,0xff0000,0.2);
				   m_levelCircle.graphics.beginFill(0x0000FF, 0);
				   m_radius += 8.3;
				   m_levelCircle.graphics.drawCircle(m_levelCircle.width/2,m_levelCircle.height/2,m_radius);
				   m_levelCircle.graphics.endFill();
				   m_levelCircle.x = stage.stageWidth/2;
				   m_levelCircle.y = stage.stageHeight/2;
				}
			
			}
		}
		
		private function PlacePawnRandom(phyPawn_:RigidBody):void
		{
			var rand:Number = Math.random();
			phyPawn_.moveTo( new Vector3D(Math.cos( (rand *  360)*(Math.PI/180) ) * (Math.random() * 200 + 400) ,Math.sin( (rand *  360) * (Math.PI / 180) ) * (Math.random() * 200 + 400),0) );
			var vec:Array =  new Array();
			vec[0] = - phyPawn_.x;
			vec[1] = - phyPawn_.y;
			var len:Number = Math.sqrt( (vec[0] * vec[0]) + (vec[1] * vec[1]) );
			//Normalise
			vec[0] /= len;
			vec[1] /= len;
					  
			phyPawn_.setAngVel(new Vector3D(0, 0, 10));
			phyPawn_.setVelocity( new Vector3D( vec[0] * 25, vec[1] * 25, 0) );
					  
				  
			//change material
			var mat:ColorMaterial = new ColorMaterial(Math.random() * 0xffffff);
			var matList:MaterialsList = new MaterialsList();
			matList.addMaterial(mat, "all");
			m_physics.getMesh(phyPawn_).material = mat;
			//m_physics.getMesh(phyPawn_).visible = false;	  
		}
			  
		public function createPlane(width:Number = 100, height:Number = 100, message:String = "Text goes here", format:TextFormat = null, alias:String = AntiAliasType.NORMAL , transparent:Boolean = true, smooth:Boolean = true):Plane
		{
        	
        	var mc:MovieClip = new MovieClip();
        	var txt:TextField = new TextField();
        	txt.wordWrap = true;
        	txt.width = width;
        	txt.height = height;
        	txt.multiline = true;
        	txt.htmlText= message;
        	
        	txt.autoSize = TextFieldAutoSize.CENTER;
        	if(format)
        		txt.setTextFormat(format);
        	
        	txt.antiAliasType = alias;
            if (transparent)
			  mc.graphics.beginFill(0x538C59, 0);
         	else
			  mc.graphics.beginFill(0xffffff,1);
        	mc.graphics.drawRect(0,0,width,height);
        	mc.graphics.endFill();
        	mc.addChildAt(txt,0);
        	
        	var mat:MovieMaterial = new MovieMaterial(mc, transparent, true, true);
        	mat.doubleSided = true;
        	mat.smooth = smooth;
        	mat.tiled = true;
        	
        	var p:Plane = new Plane(mat, width, height);
        	scene.addChild(p);
        	
        	return p;

        }
		
		public function changeText(p:Plane, width:Number = 100, height:Number = 100, message:String = "Text goes here", format:TextFormat = null, alias:String = AntiAliasType.NORMAL , transparent:Boolean = true, smooth:Boolean = true):void
		{
			var mat:MovieMaterial = MovieMaterial(p.material);
			if(mat)
			{
			   var mc:MovieClip = MovieClip(mat.movie);
			   if (mc)
			   {
				 var txt:TextField = TextField(mc.getChildAt(0));
				 txt.htmlText = message;
				 if(format)
        		   txt.setTextFormat(format);
			   }
			}   
		}
		
		public function createText(width:Number = 100, height:Number = 100, message:String = "Text goes here", format:TextFormat = null, alias:String = AntiAliasType.NORMAL , transparent:Boolean = true, smooth:Boolean = true):TextField
		{
        	var txt:TextField = new TextField();
        	txt.wordWrap = true;
        	txt.htmlText= message;
        	txt.selectable = false;
			
        	//txt.autoSize = TextFieldAutoSize.CENTER;
			format = new TextFormat("Arial", 24, 0x000000);
        	if(format)
        		txt.setTextFormat(format);
        	
        	txt.antiAliasType = alias;
                   	
 	
			return txt;
        }
		
		public function changeTextField(p:TextField, width:Number = 100, height:Number = 100, message:String = "Text goes here", format:TextFormat = null, alias:String = AntiAliasType.NORMAL , transparent:Boolean = true, smooth:Boolean = true):void
		{
				 p.htmlText = message;
				 format = new TextFormat("Arial", 24, 0x000000);
				 if(format)
        		   p.setTextFormat(format);
        	
				p.antiAliasType = alias;
		}
		
		override protected function onRenderTick(event:Event=null):void
		{
			switch(m_state)
			{
				case 0: // R games logo 
				{
					if ( (getTimer() - m_startTime) > 1000)
					{
					   removeChildAt(0);
					   
					   CreateCyclicLogoScreen();
					   m_startTime = getTimer();
					   m_state++;
					}
				}
				break;
				case 1: // Cyclic logo
				{
					if ( (getTimer() - m_startTime) > 1000)
					{
					   removeChildAt(0);
					   CreateHelpScreen();
					   m_startTime = getTimer();
					   Init();
					   mochi.as3.MochiEvents.startPlay();
					   m_state++;
					}
				}
				break;
				case 2: // Instruction screen
				{
					renderer.renderScene(scene, camera, viewport);
				}
				break;
				case 3: //game
				{
					UpdateController();
					UpdateGame();
					UpdateTimer();
			
					UpdateText();

					m_physics.fixedStep();
					//m_physics.step();
					renderer.renderScene(scene, camera, viewport);
				}
				break;
				case 4: //game over
				{
					//renderer.renderScene(scene, camera, viewport);
				}
				break;
				default:
				 trace("Invalid state");
			}
			
			
		}
		
		
	}
	
}