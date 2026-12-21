package {
    import flash.net.SharedObject;
    import flash.net.SharedObjectFlushStatus;
    import flash.events.NetStatusEvent;

    // Keep immutable strings in the local Flash store. No live evidence object
    // or display instance is shared with a saved game.
    public final class SaveBook {
        public static const PLACES:Object={
            find:"第一夜 · 仓库",desk:"第一夜 · 书桌",video:"录像带片尾",
            store:"便利店",stock:"第二夜 · 仓库",street:"店外街角",
            compare:"河道对照",board:"调查手记",lab:"地下室", "return":"假期最后一晚"
        };
        private var store:SharedObject;
        private var records:Array;
        private var pendingKey:String;
        private var previous:*;
        private var onResult:Function;
        public var problem:String="";

        public function SaveBook(list:Array,callback:Function) {
            records=list;
            onResult=callback;
            try {
                store=SharedObject.getLocal("ZhenQiGuai_NightShift");
                store.addEventListener(NetStatusEvent.NET_STATUS,status);
            } catch(e:Error) {
                problem="本地存储不可用。请在 Flash 播放器中允许本地存储。";
            }
        }

        public function get waiting():Boolean { return pendingKey!=null; }

        public function occupied(i:int):Boolean {
            return store && store.data.hasOwnProperty("slot"+i);
        }

        public function count(s:Object):int {
            var n:int=0;
            for each(var row:Array in records) if(s.flags[row[0]]===true) n++;
            return n;
        }

        private function valid(s:Object):Boolean {
            if(!s || s.version!==1 || !(s.room is String) || !PLACES.hasOwnProperty(s.room)
                || !(s.stamp is Number) || !isFinite(s.stamp) || s.stamp<=0 || s.stamp>8640000000000000
                || !(s.frame is int) || s.frame<1 || s.frame>14 || !s.flags || s.flags is Array
                || !(s.moved is Boolean) || !(s.contact is Boolean) || !(s.opened is Boolean)
                || !(s.selected is String) || !(s.hint is String) || s.hint.length>512) return false;
            var allowed:Object={pintree:true,pinsign:true};
            for each(var row:Array in records) allowed[row[0]]=true;
            var f:Object=s.flags;
            if(!(f is Object) || f is String || f is Number || f is Boolean) return false;
            for(var k:String in f) if(allowed[k]!==true || f[k]!==true) return false;
            if(s.room=="find") return count(s)==0 && !f.pintree && !f.pinsign && !s.selected;
            if(!s.moved || !f.tape || (f.warning && !f.match) || (f.family && !f.face)
                || (f.rumour && !f.shadow) || Boolean(f.match)!=Boolean(f.pintree && f.pinsign)) return false;
            if(f.proof && !(f.family && f.rumour && f.note && f.photo && f.ring && f.warning && f.arm)) return false;
            if((s.room=="lab" || s.contact || s.opened || f.cycle) && !f.proof) return false;
            if(s.selected && !(s.room=="board" && f[s.selected]===true) &&
                !(s.room=="compare" && ["tree","sign","bridge"].indexOf(s.selected)>=0)) return false;
            return true;
        }

        public function read(i:int):Object {
            if(!occupied(i)) return null;
            try {
                var s:Object=JSON.parse(store.data["slot"+i]);
                if(valid(s)) return s;
            } catch(e:Error) {}
            return null;
        }

        public function latest():int {
            var best:int=-1;
            var time:Number=0;
            for(var i:int=0;i<=3;i++) {
                var s:Object=read(i);
                if(s && s.stamp>time) {best=i;time=s.stamp;}
            }
            return best;
        }

        public function describe(s:Object):String {
            return PLACES[s.room]+(s.room=="video"?"  #"+("00"+s.frame).substr(-3):"")+"    /    "+count(s)+" 条记录";
        }

        public function timeText(s:Object):String {
            var d:Date=new Date(s.stamp);
            return d.fullYear+"."+two(d.month+1)+"."+two(d.date)+"    "+two(d.hours)+":"+two(d.minutes);
        }
        private function two(n:int):String {return ("0"+n).substr(-2);}

        public function write(i:int,s:Object):Boolean {
            if(!store || waiting || i<0 || i>3) return false;
            s.version=1;
            s.stamp=new Date().time;
            if(!valid(s)) {problem="进度校验失败，原存档已保留。";return false;}
            pendingKey="slot"+i;
            previous=store.data[pendingKey];
            try {
                store.data[pendingKey]=JSON.stringify(s);
                var result:String=store.flush();
                if(result==SharedObjectFlushStatus.PENDING) {
                    problem="正在等待本地存储许可…";
                    return false;
                }
                if(result==SharedObjectFlushStatus.FLUSHED) {
                    complete(true);
                    return true;
                }
            } catch(e:Error) {}
            complete(false);
            return false;
        }

        private function status(e:NetStatusEvent):void {
            if(!waiting) return;
            var ok:Boolean=e.info.code=="SharedObject.Flush.Success";
            complete(ok);
            onResult(ok);
        }

        private function complete(ok:Boolean):void {
            if(!ok) {
                if(previous===undefined) delete store.data[pendingKey];
                else store.data[pendingKey]=previous;
            }
            problem=ok?"":"无法写入存档，请检查 Flash 本地存储权限。";
            previous=undefined;
            pendingKey=null;
        }
    }
}
