package {
    import flash.display.*;
    import flash.geom.Point;
    import flash.events.*;
    import flash.utils.*;
    public class SlotCheck extends Investigation {
        private var route:Array;
        private var pulse:Timer;
        private var index:int=0;
        public function SlotCheck() {
            super();
            setTimeout(startTest,1100);
        }
        private function startTest():void {
            var fresh:String="slots close begin move takeTape insert play seek3 face seek12 shape seek14 shape slots write1 WAIT WAIT close visit ask askFace askShadow close stock note close photo close ring slots write2 write1 cancel close shop street compare old_tree now_tree old_sign slots write3 WAIT WAIT close now_sign street warn shop board pair_family pair_photo stock door touch touch console link west WAIT coat WAIT WAIT WAIT WAIT restart WAIT WAIT";
            var resume:String="slots WAIT WAIT load1 WAIT WAIT slots load2 cancel close visit stock slots load2 confirm WAIT slots load3 confirm WAIT now_sign street warn shop board pair_family pair_photo stock door touch touch console link west WAIT coat WAIT WAIT WAIT WAIT retry WAIT console link east west middle WAIT WAIT WAIT WAIT WAIT WAIT clean WAIT WAIT outside WAIT WAIT restart begin close resume";
            route=(targets.resume?resume:fresh).split(" ");
            trace("BOOT",targets.resume?"resume":"fresh");
            pulse=new Timer(480);
            pulse.addEventListener(TimerEvent.TIMER,step);
            pulse.start();
        }
        private function step(e:TimerEvent):void {
            if(index==route.length){trace("FINISH",getTimer());pulse.stop();return;}
            var id:String=route[index++];
            trace("ACTION",index,getTimer(),id);
            if(id=="WAIT")return;
            if(id=="TIMEOUT") {pulse.stop();setTimeout(pulse.start,46200);return;}
            var obj:Sprite=targets[id] as Sprite;
            if(!obj) {trace("ERROR missing",id);pulse.stop();return;}
            var p:Point=obj.localToGlobal(new Point(obj.width/2,obj.height/2));
            var stack:Array=stage.getObjectsUnderPoint(p);
            var top:DisplayObject=stack.pop();
            while(top && !(top is Sprite)) top=top.parent;
            if(top!=obj) {trace("ERROR occluded",id,top);pulse.stop();return;}
            obj.dispatchEvent(new MouseEvent(MouseEvent.CLICK,true,false,obj.width/2,obj.height/2));
        }
    }
}
