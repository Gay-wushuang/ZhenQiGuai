package {
    import flash.display.*;
    import flash.events.*;
    import flash.geom.*;
    import flash.text.TextField;
    import flash.utils.getTimer;
    import flash.media.Sound;
    import flash.media.SoundChannel;

    public class Investigation extends StageView {
        private var book:SaveBook;
        private var slot:int;
        private var intent:String;
        private var notice:String="";
        private var saveStatus:TextField;
        private var room:String="title";
        private var page:String="";
        private var hint:String="";
        private var evidence:Object={};
        private var keyClues:int=0;
        private var moved:Boolean=false;
        private var frameNo:int=1;
        private var playing:Boolean=false;
        private var nextFrameTime:int;
        private var pausedByHelp:Boolean=false;
        private var selected:String="";
        private var drawerTape:Bitmap;
        private var drawerFront:Bitmap;
        private var slidingBox:Boolean;
        private var doorOpened:Boolean;
        private var approaching:Boolean;
        private var boy:Bitmap;
        private var anomaly:Sprite;
        private var distortion:Number;
        private var intruder:Bitmap;
        private var fragment:Bitmap;
        private var reelLabel:TextField;
        private var replayStart:int;
        private var contact:Boolean=false;
        private var worried:Boolean=false;
        private var doubleImage:Bitmap;
        private var doubleOrigin:Number;
        private var coreGlow:Shape;
        private var meowPhase:Number=0;
        private var progress:int=0;
        private var deadline:int=0;
        private var clockText:TextField;
        private var transitionAt:int;
        private var father:Bitmap;
        private var fog:Shape;
        private var noise:Sound;
        private var channel:SoundChannel;
        private var soundKind:String;
        private static const ORDER:Array=["east","west","middle"];
        private static const RECORDS:Array=[
            ["tape","无标签录像带"],["face","戴眼镜的男人"],["arm","伸进画面的手"],
            ["shadow","第 14 帧黑影"],["family","阿宁的证词"],["rumour","店长的怪病"],
            ["note","研究笔记"],["photo","父子旧照"],["ring","断裂的铜环"],
            ["match","河道机位"],["warning","街角的警告"],["proof","父子关系"],["cycle","接触记录"]
        ];

        public function Investigation() {
            if(stage) boot();
            else addEventListener(Event.ADDED_TO_STAGE,boot);
        }
        private function boot(e:Event=null):void {
            removeEventListener(Event.ADDED_TO_STAGE,boot);
            stage.scaleMode=StageScaleMode.SHOW_ALL;
            stage.align="";
            stage.addEventListener(KeyboardEvent.KEY_DOWN,keyDown);
            addEventListener(Event.ENTER_FRAME,tick);
            book=new SaveBook(RECORDS,flushResult);
            reset();
        }
        private function reset():void {
            evidence={};
            keyClues=0;
            moved=playing=contact=pausedByHelp=slidingBox=doorOpened=approaching=false;
            selected="";
            progress=deadline=0;
            frameNo=1;
            go("title");
        }
        private function gain(id:String):void {
            if (!evidence[id]) {
                evidence[id]=true;
                keyClues++;
            }
        }
        private function go(dest:String,message:String=""):void {
            var old:Sprite=layer;
            var from:String=room;
            clearHighlights();
            playing=dest=="video" && from=="desk";
            room=dest;
            page="";
            hint=message;
            selected="";
            render();
            transitionAt=getTimer();
            if(dest=="lab" || dest=="fog" || dest=="black" || from=="black" || dest=="true" || dest=="normal")
                dissolve(old,480,0.80);
            else if(dest=="video" || dest=="panel" || dest=="stow" || dest=="healed")
                dissolve(old,200,0.08);
            else dissolve(old,350,0.52);
        }
        private function modal(id:String):void {
            var old:Sprite=layer;
            clearHighlights();
            page=id;
            render();
            dissolve(old,175);
        }
        private function say(line:String):void {
            hint=line;
            render();
        }
        private function keyDown(e:KeyboardEvent):void {
            if (busy) return;
            if (e.keyCode==83 && targets.slots && !e.ctrlKey && !e.altKey) act("slots");
            else if (e.keyCode==27 && targets.close) act("close");
            else if (!page && room=="video") {
                if (e.keyCode==32) act("play");
                if (e.keyCode==37) act("prev");
                if (e.keyCode==39) act("next");
            }
        }

        private function tick(e:Event):void {
            var now:int=getTimer();
            animateView(now);
            if(doubleImage) {
                anomaly.alpha=distortion;
                doubleImage.alpha=0.28+Math.sin(now/80)*0.17;
                doubleImage.x=doubleOrigin+Math.round(4*Math.sin(now/85));
            }
            if(coreGlow) coreGlow.alpha=0.77+0.22*Math.cos(now/300);
            if (playing && now>=nextFrameTime) {
                if (frameNo==14) {
                    playing=false;
                    frameNo=5;
                    checkpoint();
                    hint="刚才有什么闪过去了。暂停后逐帧查看，直接点画面里可疑的地方。";
                } else frameNo++;
                nextFrameTime=now+(frameNo<=4?1350:105);
                render();
            }
            if (room=="panel") {
                var left:int=Math.max(0,Math.ceil((deadline-now)/1000));
                if (clockText) clockText.text=left+" s";
                if(now>=deadline) lose("倒计时归零，铜环里传来一阵刺耳的啸叫。");
            }
            var elapsed:int=now-transitionAt;
            if(room=="collapse" && father) {
                father.alpha=Math.max(0,1-elapsed/2100);
                father.x+=Math.sin(elapsed*0.05)*1.6;
                if(elapsed>2300) go("healed");
            }
            if(room=="stow" && drawerTape) {
                var amount:Number=Math.min(1,elapsed/1250);
                var lift:Number=Math.min(1,amount*1.65);
                var glide:Number=lift*lift*(3-2*lift);
                drawerTape.x=741+190*glide;
                drawerTape.y=407+111*glide-54*Math.sin(Math.PI*glide);
                drawerTape.alpha=Math.min(1,Math.max(0,(0.76-amount)*7));
                drawerFront.y=521+Math.round(43*Math.min(1,amount*4,(1-amount)*3.5));
                if(elapsed>1600) go("normal");
            }
            if(page=="restored" && reelLabel) {
                var restoredFrame:int=Math.min(14,5+int((now-replayStart)/165));
                reelLabel.text=digits(restoredFrame)+"    /    片尾恢复了，门边只有他们两个。";
            }
            if(room=="black" && elapsed>1050) go("bad");
            if(fog) fog.alpha=0.12+0.055*Math.sin(now/970);
        }

        // Short synthesized sounds are triggered only by story events.
        private function sound(kind:String):void {
            if(channel) channel.stop();
            soundKind=kind;
            meowPhase=0;
            noise=new Sound();
            noise.addEventListener(SampleDataEvent.SAMPLE_DATA,samples);
            channel=noise.play();
        }
        private function samples(e:SampleDataEvent):void {
            var limit:int=(soundKind=="key" || soundKind=="relay")?8192:57344;
            if(e.position>=limit) return;
            for(var i:int=0;i<4096;i++) {
                var t:Number=(e.position+i)/44100;
                var p:Number=t%0.57;
                var v:Number;
                var hiss:Number=Math.random()-0.5;
                if(soundKind=="cat") {
                    var pitch:Number=460+240*Math.sin(8*p)-190*p+(t<0.57?60:0);
                    meowPhase+=6.283185*pitch/44100;
                    var voice:Number=Math.sin(meowPhase)+0.37*Math.sin(2*meowPhase)+0.18*Math.sin(3*meowPhase);
                    v=p<0.43 && t<1.14 ? voice*Math.sin(p*7.30)*0.084 : 0;
                } else if(soundKind=="static") {
                    v=hiss*Math.max(0,1-t)*0.14;
                } else if(soundKind=="spool") {
                    v=0.08*hiss*Math.exp(-5*t)+0.052*Math.sin(6.283*(90*t+210*t*t))*Math.exp(-6*t);
                } else {
                    var f:Number=soundKind=="relay"?170:660;
                    v=(hiss*0.21+0.095*Math.sin(6.283*f*t))*Math.exp(-48*t);
                    if(soundKind=="relay" && t>0.069) v+=hiss*0.24*Math.exp(-56*(t-0.069));
                }
                e.data.writeFloat(v);
                e.data.writeFloat(v);
            }
        }

        private function header(title:String):void {
            shade(0,0,1280,115,Math.PI/2,0.93);
            skin("lamp",29,30,18,18);
            label(title,55,20,720,21,PAPER,true);
            label("调查记录   "+keyClues,930,24,165,16,MINT,false,"right");
            saveStatus=label(book.problem?"存档异常":"",658,24,116,16,GOLD,true,"right");
            button("slots","存档 / 读档",792,16,137);
            button("help","操作说明",1114,16,130);
        }
        private function footer(line:String,nav:Array):void {
            shade(0,524,1280,196,-Math.PI/2,1);
            var x:int=1244;
            for(var i:int=nav.length-1;i>=0;i--) {
                var item:Array=nav[i];
                x-=item[2];
                button(item[0],item[1],x,636,item[2],i==nav.length-1);
                x-=10;
            }
            tip=label("",38,574,730,17,GOLD,true);
            label(hint?hint:line,38,618,x-56,19,PAPER,false,"left",86);
        }
        private function render():void {
            clearStage();
            saveStatus=null;
            clockText=null;
            father=null;
            doubleImage=null;
            coreGlow=null;
            fog=null;
            switch(room) {
                case "title": opening(); break;
                case "find": case "stock": warehouse(); break;
                case "desk": case "return": case "stow": desk(); break;
                case "video": video(); break;
                case "store": shop(); break;
                case "street": street(); break;
                case "compare": river(); break;
                case "board": board(); break;
                case "lab": case "collapse": case "healed": lab(); break;
                case "panel": controls(); break;
                case "fog": case "black": case "bad": case "true": case "normal": ending(); break;
            }
            if(page) {
                clearHighlights();
                overlay();
            }
            trace("VIEW",room,page||"-",keyClues,frameNo,progress);
        }

        private function opening():void {
            scene("store_exterior_night");
            idle(place("char_cat_sleeping",503,555,45,true));
            shade(0,0,880,720,0,0.96);
            shade(0,430,1280,290,-Math.PI/2,0.84);
            skin("lamp",78,144,21,21);
            label("夜 班 录 像     /     01",109,139,510,19,MINT,true);
            photo("ui_logo",68,187,477);
            label("别在第 14 帧停太久。",78,359,560,28);
            var last:int=book.latest();
            if(last>=0) {
                var saved:Object=book.read(last);
                button("resume","继续调查     ›",80,434,204,true,55);
                label(book.describe(saved),300,445,536,18,PAPER,true);
            }
            button("begin",last>=0?"重新开始":"开始调查     ›",80,514,175,last<0,51);
            button("slots","读取存档",267,514,146,false,51);
            button("help","操作说明",425,514,144,false,51);
            if(book.problem) label(book.problem,80,583,715,18,GOLD);
            label("最后十帧    /    THE LAST TEN FRAMES",78,643,740,16,FAINT);
        }
        private function warehouse():void {
            scene("warehouse");
            var first:Boolean=room=="find";
            var door:DisplayObject;
            if(!evidence.proof) door=place("prop_locked_door",610,531,333);
            else {
                door=edge([536,529,536,196,681,196,681,530]);
                if(!doorOpened) {
                    doorOpened=true;
                    var gate:Bitmap=place("prop_locked_door",610,531,333);
                    var wide:Number=gate.width;
                    tween(610,function(t:Number):void {
                        var p:Number=Math.max(0,(t-0.32)/0.68);
                        gate.width=wide*(1-p);
                        gate.alpha=Math.min(1,(1-p)*5);
                    },315);
                }
            }
            idle(place("char_protagonist_idle",267,605,322,true));
            if(first && moved) {
                spot("takeTape","捡起无标签的录像带",697,499,121,79,place("tape",757,564,52,true));
            }
            if(!first) {
                if(!evidence.note) spot("note","翻阅旧笔记",421,499,106,91,place("prop_old_note",474,580,71,true));
                if(!evidence.photo) spot("photo","捡起夹在货架下的旧照",799,450,84,96,place("prop_photo_father_son",841,538,78,true));
                if(!evidence.ring) {
                    fragment=place("prop_device_fragment",723,582,55,true);
                    spot("ring","拾取弧形残件",670,515,107,75,fragment);
                }
            }
            var box:Bitmap=place("carton",moved?1008:754,591,113,true);
            if(!moved) spot("move","移开纸箱",645,468,215,130,box);
            if(slidingBox) {
                var shadow:DisplayObject=layer.getChildAt(layer.getChildIndex(box)-1);
                var endX:Number=box.x;
                slidingBox=false;
                tween(500,function(t:Number):void {
                    shadow.x=Math.round(-254*(1-t));
                    box.x=endX+shadow.x;
                },330);
            }
            spot("door",evidence.proof?"沿楼梯下去":"查看铁门上的锁",537,200,144,330,door);
            header(first?"第一夜   /   便利店仓库":"第二夜   /   仓库");
            if(first) footer(moved?"箱子底下压着一卷磁带，标签被撕掉了。":"假期打工的第一晚，店长让我把过道的纸箱挪到右边。",[]);
            else footer(evidence.proof?"阿宁打开了挂锁。点楼梯下楼。":"旧货里还藏着什么？把找到的东西带回书桌整理。",[["shop","回店里",116],["board","整理证据",132]]);
        }
        private function desk():void {
            scene("home_desk");
            if(room=="stow") {
                rect(897,521,202,55,0x0B100F);
                drawerTape=place("tape",808,474,67);
                var front:BitmapData=new BitmapData(202,51,false);
                front.copyPixels(bitmapDataFor("scene_home_desk"),new Rectangle(897,521,202,51),new Point());
                drawerFront=new Bitmap(front);
                drawerFront.x=897;
                drawerFront.y=521;
                layer.addChild(drawerFront);
                footer("假期结束了。这卷录像带，还是放回抽屉吧。",[]);
                return;
            }
            var cassette:Bitmap=place("tape",808,474,67,true);
            header(room=="return"?"假期最后一晚   /   书桌":"第一夜   /   回到家");
            if(room=="return") {
                spot("drawer","把录像带放回抽屉",897,519,201,56,edge([897,569,897,521,1098,521,1098,569,897,569]));
                footer("就到这里吧。把带子收进右手边的抽屉。",[["board","继续调查",151]]);
            } else {
                spot("insert","播放录像带",732,386,150,97,cassette);
                footer("家里还有一台能读这种老带子的机器。",[["insertButton","播放录像带",165]]);
            }
        }
        private function video():void {
            rect(0,0,1280,720,0x071519);
            skin("panel",11,54,997,576);
            skin("panel",1006,68,263,554);
            var n:int=frameNo;
            var x:int=29;
            var y:int=72;
            if(n==1) photo("scene_river_vlog",x,y,960);
            else if(n<=4) {
                photo("scene_vlog_store_day",x,y,960);
                place("char_cat_sleeping",329,483,26);
                if(n>=3) place("char_scholar_normal",440,517,171);
            } else {
                var plate:String=n<9?"005":n<12?"009":n<14?"012":"014";
                photo("vhs_frame_"+plate,x,y,960);
                if(n!=5 && n!=9 && n!=12 && n!=14) {
                    var source:BitmapData=bitmapDataFor("vhs_frame_"+plate);
                    var yy:int=60+(n*71)%400;
                    var strip:Bitmap=new Bitmap(new BitmapData(924,14,false));
                    strip.bitmapData.copyPixels(source,new Rectangle(n%2?0:32,yy,924,14),new Point());
                    strip.x=x+15;
                    strip.y=y+yy;
                    layer.addChild(strip);
                }
            }
            for(var line:int=y;line<612;line+=4) rect(x,line,960,1,0x071516,0.19);
            rect(x+16,y+14,154,33,INK,0.87);
            label((playing?"▶  PLAY":"Ⅱ  HOLD")+"    "+digits(n),x+24,y+18,148,16,PAPER,true);
            if(!playing) {
                bind("look",x,y,960,540);
                if(n>=3 && n<=14) bind("face",400,338,85,184);
                if(n>=12) bind("shape",605,n==14?230:284,120,n==14?286:229);
            }
            header("第一夜   /   录像带片尾");
            label("取证记录",1030,92,225,24,PAPER,true);
            var clues:Array=[["face","戴眼镜的男人"],["arm","画面右侧的长臂"],["shadow","非人的轮廓"]];
            for(var i:int=0;i<clues.length;i++) {
                var ok:Boolean=evidence[clues[i][0]];
                label(ok?"✓   "+clues[i][1]:"—   尚未辨认",1030,153+i*42,222,18,ok?MINT:FAINT);
            }
            if(evidence.shadow && n==14 && !playing) {
                place("char_shadow_entity",1126,537,106);
            }
            label(hint || (playing?"片尾只有十四帧。":"暂停时可点画面取证。\n看看店门口的人和右侧卷帘门。"),1030,301,215,18,PAPER,false,"left",207);
            button("visit","去店里问阿宁",1028,551,218,true);
            button("prev","‹  上一帧",29,641,117);
            button("play",playing?"暂停":"播放",157,641,112,true);
            button("next","下一帧  ›",280,641,117);
            for(i=1;i<=14;i++) {
                var px:int=419+(i-1)*44;
                keycap(px,642,40,44,i==n);
                label(String(i),px,651,39,16,i==n?INK:PAPER,true,"center");
                bind("seek"+i,px,641,39,46);
            }
            label(digits(n)+"  /  014",1052,645,190,21,MINT,true,"right");
        }
        private function digits(n:int):String {return ("00"+n).substr(-3);}
        private function seek(n:int):void {
            playing=false;
            frameNo=Math.max(1,Math.min(14,n));
            hint="";
            render();
        }
        private function shop():void {
            scene("store_interior");
            idle(place("char_protagonist_idle",456,612,356,true));
            var aning:Bitmap=place("char_aning_smile",982,580,358);
            idle(aning);
            photo("store_counter_foreground");
            spot("ask","向阿宁出示证据",929,218,106,182,aning);
            spot("stock","进仓库",540,201,141,329,edge([540,529,540,199,679,199,679,529]));
            header("第二夜   /   便利店");
            footer("阿宁在柜台后面。点她出示证据，后面的绿门通向仓库。",
                [["rewatch","回看录像",118],["street","去街上",108],["board","整理证据",128]]);
        }
        private function street():void {
            scene("store_exterior_night");
            var cat:Bitmap=place("char_cat_sleeping",388,555,37,true);
            idle(cat);
            idle(place("char_protagonist_idle",546,603,252,true));
            spot("cat","看看门口的橘猫",341,503,91,57,cat);
            if(evidence.match && !evidence.warning) {
                intruder=place("char_blackcoat",1044,537,217,true);
                idle(intruder);
                spot("warn","转身看跟着你的人",990,311,108,232,intruder);
            }
            header("第二夜   /   店外");
            footer(evidence.match&&!evidence.warning?"我停下，身后的脚步声也停了。":"录像里有条河。穿过右边的巷子就到了。",
                [["shop","回店里",118],["compare","核对河道",145]]);
        }
        private function river():void {
            rect(0,0,1280,720,INK);
            header("机位核对   /   河道");
            label("录像   ·   多年前",34,107,400,21,GOLD,true);
            label("现场   ·   今晚",654,107,400,21,MINT,true);
            var anchors:Array=[["tree",161,285],["sign",466,104],["bridge",513,185]];
            for(var side:int=0;side<2;side++) {
                var x:int=35+620*side;
                skin("panel",x-14,144,618,363);
                photo(side?"scene_river_now":"scene_river_vlog",x,159,590);
                for each(var a:Array in anchors) {
                    var px:int=x+a[1]*590/640;
                    var py:int=159+a[2]*590/640;
                    var done:Boolean=evidence["pin"+a[0]];
                    if(done || (!side && selected==a[0])) {
                        var ring:Shape=new Shape();
                        ring.graphics.lineStyle(3,done?MINT:GOLD);
                        ring.graphics.drawCircle(px,py,27);
                        layer.addChild(ring);
                    }
                    bind((side?"now_":"old_")+a[0],px-36,py-36,72,72);
                }
            }
            label("固定参照物     "+((evidence.pintree?1:0)+(evidence.pinsign?1:0))+"    /    2",34,526,680,18,MINT);
            footer("先点左图的树根或路牌，再点右图对应位置。远处的桥已翻修。",[["street","返回街角",151]]);
        }
        private function board():void {
            scene("home_desk");
            rect(0,0,1280,720,INK,0.46);
            skin("book",26,66,1228,538);
            header("调查手记   /   夜间整理");
            label("已确认的事实",88,121,490,26,0x753B25,true);
            var count:int=0;
            for each(var row:Array in RECORDS) {
                if(!evidence[row[0]]) continue;
                var x:int=86+(count%2)*252;
                var y:int=176+int(count/2)*50;
                var chosen:Boolean=selected==row[0];
                if(chosen) rect(x,y,240,41,0xC87734,0.48);
                if(ready()&&!evidence.proof) bind("pair_"+row[0],x,y,241,43);
                label((chosen?"●   ":"✓   ")+row[1],x+8,y+5,228,19,chosen?0x872D1C:0x183838,true);
                count++;
            }

            label("谁留下了录像带？",701,121,482,26,0x753B25,true);
            label(nextLead(),701,179,460,20,INK,false,"left",175);
            if(evidence.note) button("read","重读笔记",707,351,164);
            if(evidence.photo) button("seePhoto","查看旧照",884,351,164);
            if(ready()&&!evidence.proof) {
                label(selected?"已选一项，再选一项与它互证。":"在左侧选两条能证明父子关系的记录。",704,433,476,18,0x713620,true);
            }
            if(evidence.proof) button("stock","回仓库开门",707,433,220,true);
            footer("整理完证据，可以回店继续询问。",evidence.proof?
                [["shop","回到店里",145]]:[["finish","结束假期",135],["shop","继续调查",148]]);
        }
        private function ready():Boolean {
            return evidence.family && evidence.rumour && evidence.note && evidence.photo &&
                   evidence.ring && evidence.match && evidence.warning && evidence.arm && evidence.shadow;
        }
        private function nextLead():String {
            if(evidence.proof) return "相片上的父亲就是录像里的学者。阿宁听我说完，替我打开了仓库的挂锁。";
            if(!evidence.face) return "回放第 3 帧。点一下门口的人，留下他清晰的正脸。";
            if(!evidence.arm || !evidence.shadow) return "录像片尾的卷帘门前，有东西伸了进来。分别检查第 12 帧和第 14 帧。";
            if(!evidence.family || !evidence.rumour) return "把录像里男人的正脸和最后那道影子，分别出示给阿宁。";
            if(!evidence.note || !evidence.photo || !evidence.ring) return "回仓库找齐旧照、研究笔记和铜环残件。";
            if(!evidence.match) return "从店外去河道，核对树根和路牌，确认录像的拍摄地点。";
            if(!evidence.warning) return "回到街角。是谁一直跟在后面？";
            return "录像里的人戴着方眼镜。要让阿宁相信他和店长的关系，得把一张有题字的东西和一份口头记录对上。";
        }

        private function chenyu(normal:Boolean):void {
            var cx:int=normal && room!="healed"?593:473;
            boy=place("char_chenyu_normal",cx,566,288,true);
            if(normal) idle(boy);
            if(normal && !approaching) return;
            var ground:DisplayObject=layer.getChildAt(layer.getChildIndex(boy)-1);
            var endX:Number=boy.x;
            anomaly=new Sprite();
            doubleImage=place("char_chenyu_normal",cx+11,563,288);
            doubleOrigin=doubleImage.x;
            doubleImage.transform.colorTransform=new ColorTransform(0.5,1.3,1.2,0.36);
            anomaly.addChild(doubleImage);
            for(var i:int=0;i<4;i++) anomaly.addChild(rect(cx-47,309+i*13,98,3,0x77CBC4,0.57));
            layer.addChild(anomaly);
            // Keep the echo until contact. On release it returns before he steps back.
            var step:Function=function(t:Number):void {
                ground.x=Math.round((normal?-120:120)*(1-t));
                anomaly.x=ground.x;
                boy.x=endX+ground.x;
                distortion=normal?Math.min(1,(1-t)*5):Math.min(1,t*6);
                anomaly.alpha=distortion;
                boy.transform.colorTransform=new ColorTransform(1-0.37*distortion,1-0.11*distortion,
                    1+0.13*distortion,1,0,6*distortion,9*distortion);
            };
            if(approaching) {
                approaching=false;
                tween(440,step,305);
            } else step(1);
        }
        private function lab():void {
            scene("basement_device");
            var off:Boolean=room!="lab";
            var core:Bitmap=place("prop_device_core",679,559,299,true);
            if(!off) {
                var light:Shape=new Shape();
                var mat:Matrix=new Matrix();
                mat.createGradientBox(214,217,0,572,197);
                light.graphics.beginGradientFill("radial",[GOLD,GOLD],[0.56,0],[0,255],mat);
                light.graphics.drawCircle(679,305,106);
                layer.addChild(light);
                coreGlow=light;
            }
            chenyu(contact||off);
            idle(place("char_protagonist_flashlight",291,618,303,true));
            if(room!="healed") {
                father=place("char_scholar_distorted",931,612,395,true);
                if(room=="lab") idle(father,4);
            }
            if(room=="lab") {
                header("第三夜   /   地下室");
                spot("touch",contact?"请陈屿松手":"让陈屿握住机壳",contact?531:423,281,95,285,boy);
                spot("console","查看装置面板",626,374,122,177,core);
                footer("长臂怪物的衣领和镜框……是陈父。那街角的人又是谁？点陈屿让他靠近机器。",
                    [["stock","回仓库",120],["consoleBtn","查看面板",138]]);
            } else if(room=="collapse") {
                footer("电流停了。陈父的轮廓正从灯光里一片片消散。",[]);
            } else {
                footer("陈屿松开手，第一次完整地说出了我的名字。",[["clean","重看第 14 帧",175]]);
            }
        }
        private function diagram(x:int,y:int):void {
            label("研究笔记   /   关机规程",x,y,580,22,GOLD,true);
            label("先断开回流，再隔离线圈。\n等铜环停止发热，最后才可以切断总源。",x,y+50,570,20,PAPER,false,"left",105);
            label("结构图    ·    从机背观察",x,y+166,580,18,MINT,true);
            var names:Array=["回流  B","总源  C","线圈  A"];
            rect(x+58,y+253,377,3,FAINT);
            for(var i:int=0;i<3;i++) {
                var xx:int=x+175*i;
                skin("panel",xx,y+218,145,72);
                label(names[i],xx,y+237,145,21,PAPER,true,"center");
            }
            label("面板从正面操作，字母与背面一致。",x,y+316,576,17,FAINT);
        }
        private function controls():void {
            scene("basement_device");
            rect(0,0,1280,720,INK,0.57);
            skin("panel",19,18,1242,681);
            label("紧急停机   /   正面控制台",64,68,795,27,PAPER,true);
            clockText=label("",1010,57,194,38,GOLD,true,"right");
            diagram(62,165);
            skin("panel",643,116,558,462);
            place("prop_device_fragment",923,266,99);
            label("铜环已接回    ·    断开 "+progress+" / 3",669,294,511,22,MINT,true,"center");
            var ids:Array=["west","middle","east"];
            for(var i:int=0;i<3;i++) {
                var disabled:Boolean=ORDER.indexOf(ids[i])<progress;
                var x:int=685+165*i;
                var title:String=["A","C","B"][i];
                var lever:Bitmap=skin("switch",x+19,367,106,117);
                var bulb:Bitmap=skin("lamp",x+26,507,20,20);
                if(disabled) {
                    lever.scaleY=-lever.scaleY;
                    lever.y+=117;
                    lever.alpha=0.54;
                    bulb.alpha=0.24;
                } else bind(ids[i],x,359,144,181);
                label(title+(disabled?" 已断":" 接通"),x+50,500,96,18,disabled?FAINT:GOLD,true);
            }
            label("铜环正迅速发热。误切或超时都会失去控制。",61,610,1100,20,GOLD);
        }
        private function lose(reason:String):void {
            sound("static");
            go("fog",reason+"   雾里只剩店门口那件外套。");
        }
        private function ending():void {
            if(room=="black") { rect(0,0,1280,720,0);return; }
            var mist:Boolean=room=="bad"||room=="fog";
            scene(mist?"fog_world":"store_exterior_night");
            place(room=="true"?"char_cat_awake":"char_cat_sleeping",391,555,48,true);
            if(mist) {
                if(room=="fog") {var coat:Bitmap=place("prop_black_coat",299,514,212);}
                else place("char_protagonist_back_fog",737,619,318,true);
                fog=rect(0,0,1280,720,0xBFD2CF,0.13);
            }
            if(room=="fog") {
                spot("coat","伸手取下黑外套",238,290,119,234,coat);
                footer("店门口挂着一件黑衣。",[]);
                return;
            }
            shade(0,350,1280,370,-Math.PI/2,1);
            var title:String=room=="true"?"真结局    /    天亮之前":room=="normal"?"普通结局    /    假期结束":"坏结局    /    灰雾";
            label(title,58,557,790,19,GOLD,true);
            label(room=="true"?"这个世界真奇怪啊。":room=="normal"?"真奇怪了这个假期。":"真是奇怪啊这个世界。",55,594,900,38,PAPER,true);
            button("restart","返回标题",1057,610,165,true);
            var retry:Object=book.read(0);
            if(room=="bad" && retry && retry.room=="lab") button("retry","重试停机",868,610,170);
        }
        private function overlay():void {
            targets={};
            inputLayer.removeChildren();
            rect(0,0,1280,720,0x000B0E,0.65);
            skin("panel",198,86,884,548);
            button("close","返回    ×",904,122,125);
            switch(page) {
                case "slots": slotMenu();break;
                case "confirm": confirmMenu();break;
                case "help":
                    label("值班手册",270,151,560,34,GOLD,true);
                    label("留意物件边缘的微光，移上去会更亮，画面下方会显示动作。\n录像可用空格播放或暂停，方向键逐帧。暂停后点画面取证。\n向阿宁分别出示证据，再到店外比对两个年代的机位。\n在调查手记里重读记录、推断身份，也能提前结束假期。\n接回铜环才开始 45 秒倒计时。根据笔记和图纸依次停机。\n\n按 S 打开存档与读档，Esc 返回。停机前自动保存。",270,240,750,20,PAPER,false,"left",330);
                    break;
                case "ask":
                    label("阿宁",268,147,600,30,GOLD,true);
                    idle(place(worried?"ui_aning":"char_aning_smile",908,579,373),3);
                    label(hint||"你昨晚翻出来的那卷带子？\n给我看看，你拍到了什么？",270,219,541,21,PAPER,false,"left",154);
                    if(evidence.face) button("askFace","出示    戴眼镜的男人",271,389,302);
                    if(evidence.arm) button("askArm","出示    伸进画面的手",271,452,302);
                    if(evidence.shadow) button("askShadow","出示    第 14 帧黑影",271,515,302);
                    if(!evidence.face&&!evidence.arm&&!evidence.shadow) label("还没有截到证据。回放时试着点一下人脸。",270,435,540,18,MINT);
                    break;
                case "note":
                    diagram(275,167);
                    label("扉页写着「时间延伸试验」。封底画着一个缺口。",274,535,740,18,GOLD);
                    break;
                case "photo":
                    place("prop_photo_father_son",450,543,363);
                    label("照片背面",661,220,314,27,GOLD,true);
                    label("“和小屿在河边。”\n\n这副眼镜……\n我在录像里见过。",661,290,344,21,PAPER,false,"left",231);
                    break;
                case "commit":
                    label("铜环的缺口",273,170,510,30,GOLD,true);
                    place("prop_device_fragment",394,406,116);
                    label("停机前自动保存。接回后只有 45 秒。\n按错开关或超时会被卷入装置。\n笔记和结构图会留在控制台上。",564,248,466,19,PAPER,false,"left",165);
                    button("link","接回铜环，开始停机",554,478,334,true);
                    break;
                case "restored":
                    photo("scene_vlog_store_day",245,169,790);
                    place("char_cat_sleeping",491,507,21);
                    place("char_scholar_normal",583,535,141);
                    rect(245,541,790,73,INK);
                    reelLabel=label("014    /    片尾恢复了，门边只有他们两个。",260,560,562,19);
                    button("outside","到店外去",856,554,155,true);
                    break;
            }
        }

        private function snapshot():Object {
            return {room:room,frame:frameNo,flags:evidence,moved:moved,opened:doorOpened,
                contact:contact,selected:selected,hint:page=="ask"?"":hint};
        }

        private function checkpoint():void {
            if(!SaveBook.PLACES.hasOwnProperty(room)) return;
            if(!book.write(0,snapshot())) {
                trace("SAVE ERROR",book.problem);
                if(saveStatus) saveStatus.text="存档异常";
            }
        }

        private function flushResult(ok:Boolean):void {
            if(page=="slots") {
                notice=ok?"进度已写入本机。":book.problem;
                render();
            } else if(saveStatus) saveStatus.text=ok?"":"存档异常";
        }

        private function restore(i:int):void {
            var data:Object=book.read(i);
            if(!data || book.waiting) {
                notice="无法读取该记录，请检查存储权限或选择其他存档。";
                modal("slots");
                return;
            }
            clearHighlights();
            var old:Sprite=layer;
            room=data.room;
            evidence=data.flags;
            keyClues=book.count(data);
            moved=data.moved;
            frameNo=data.frame;
            doorOpened=data.opened;
            contact=data.contact;
            selected=data.selected;
            hint=data.hint;
            progress=deadline=0;
            playing=pausedByHelp=approaching=slidingBox=worried=false;
            page="";
            transitionAt=getTimer();
            render();
            dissolve(old,315,0.35);
            trace("LOADED",i,room,keyClues,frameNo,selected,contact);
        }

        private function writeManual():void {
            var ok:Boolean=book.write(slot,snapshot());
            notice=ok?"已保存到手动档 0"+slot+"。":book.problem;
            trace("MANUAL",slot,ok,room,keyClues,frameNo);
            modal("slots");
        }

        private function slotMenu():void {
            var inGame:Boolean=room!="title";
            label(inGame?"存档  /  读档":"读取进度",258,130,436,29,GOLD,true);
            if(inGame) button("home","返回标题",738,122,147);
            label("本机记录    /    自动档随调查更新，手动档由你保管。",260,183,729,17,FAINT);
            for(var i:int=0;i<=3;i++) {
                var y:int=226+i*80;
                var record:Object=book.read(i);
                var occupied:Boolean=book.occupied(i);
                var name:String=i==0?"自动档":"手动 0"+i;
                label(name,259,y+10,108,19,i?PAPER:GOLD,true);
                if(record) {
                    label(book.describe(record),378,y,370,18,PAPER,true);
                    label(book.timeText(record),378,y+29,340,16,FAINT);
                } else label(occupied?"版本不符或数据损坏":"空白录像带",378,y+10,340,18,FAINT);
                if(!book.waiting && i && inGame) button("write"+i,occupied?"覆盖":"存档",761,y+4,115,!occupied);
                if(!book.waiting && record) button("load"+i,"读取",891,y+4,124,!inGame);
            }
            label(book.problem || notice || "读档后录像会停在保存的帧。",258,552,773,17,GOLD,false,"left",56);
        }

        private function confirmMenu():void {
            var title:String;
            var line:String;
            var command:String;
            switch(intent) {
                case "new":
                    title="重新开始调查？";
                    line="新进度将替换自动档。三个手动档都会保留。";
                    command="开始新调查";
                    break;
                case "home":
                    title="回到标题画面？";
                    line="下次可从最近一次存档继续。需要保留当前位置时，请先手动存档。";
                    command="返回标题";
                    break;
                case "write":
                    title="覆盖手动档 0"+slot+"？";
                    line="原记录会被当前进度替换，覆盖后无法撤销。";
                    command="确认覆盖";
                    break;
                default:
                    title=slot?"读取手动档 0"+slot+"？":"读取自动档？";
                    line="将离开当前调查。继续操作后，自动档会跟随读取的进度更新。";
                    command="确认读取";
            }
            label(title,266,196,725,30,GOLD,true);
            label(line,268,269,720,21,PAPER,false,"left",108);
            var record:Object=book.read(slot);
            if(intent!="home" && record) label(book.describe(record)+"     "+book.timeText(record),268,389,730,18,MINT);
            button("cancel","取消",267,473,164);
            button("confirm",command,783,473,225,true);
        }

        private function saveAction(id:String):Boolean {
            if(id=="resume") {restore(book.latest());return true;}
            if(id=="retry") {restore(0);return true;}
            if(id=="slots") {
                pausedByHelp=playing;
                playing=false;
                notice="";
                modal("slots");
                return true;
            }
            if(id=="home" || (id=="begin" && book.occupied(0))) {
                slot=0;
                intent=id=="home"?"home":"new";
                modal("confirm");
                return true;
            }
            if(id.indexOf("load")==0 || id.indexOf("write")==0) {
                slot=int(id.charAt(id.length-1));
                intent=id.indexOf("load")==0?"load":"write";
                if(intent=="write" && !book.occupied(slot)) writeManual();
                else if(intent=="load" && room=="title") restore(slot);
                else modal("confirm");
                return true;
            }
            if(page=="confirm") {
                if(id=="confirm") {
                    if(intent=="new") {go("find");checkpoint();}
                    else if(intent=="home") reset();
                    else if(intent=="write") writeManual();
                    else restore(slot);
                } else modal(intent=="new"?"":"slots");
                return true;
            }
            return false;
        }

        override protected function act(id:String):void {
            if(id=="insert" || id=="insertButton" || id=="play") sound("spool");
            else if(id=="link" || ORDER.indexOf(id)>=0) sound("relay");
            else sound("key");
            if(saveAction(id)) return;
            // Only commit settled player choices. Loading and opening menus never write.
            if(id=="link") checkpoint();
            handleAction(id);
            if(id!="help" && id!="close" && id!="restart" && id!="ask" && id!="console" && id!="consoleBtn")
                checkpoint();
        }

        private function handleAction(id:String):void {
            if(id=="close") {
                if(page=="ask") hint="";
                if(pausedByHelp) { playing=true;nextFrameTime=getTimer()+500;pausedByHelp=false; }
                modal("");
                return;
            }
            if(id=="help") {
                pausedByHelp=playing;
                playing=false;
                modal("help");
                return;
            }
            if(id.indexOf("pair_")==0) {
                var picked:String=id.substr(5);
                if(selected=="") {selected=picked;say("现在点选第二条。");return;}
                if(selected==picked) {selected="";say("已取消选择。");return;}
                if((selected=="family" && picked=="photo") || (selected=="photo" && picked=="family")) {
                    gain("proof");
                    hint="阿宁认出了旧照。她从柜台下拿出钥匙，替我打开了仓库的锁。";
                } else hint="这两条还不能同时确认姓名和关系。找找阿宁说过的话。";
                selected="";
                render();
                return;
            }
            if(id.indexOf("seek")==0) {seek(int(id.substr(4)));return;}
            if(id.indexOf("old_")==0 || id.indexOf("now_")==0) {
                matchPin(id);
                return;
            }
            switch(id) {
                case "begin": go("find"); break;
                case "move": slidingBox=true;moved=true;say("里面有一卷录像带。");break;
                case "takeTape": gain("tape");go("desk");break;
                case "insert": case "insertButton":
                    go("video");
                    nextFrameTime=getTimer()+1850;
                    break;
                case "rewatch": go("video");break;
                case "play":
                    if(!playing && frameNo==14) frameNo=1;
                    playing=!playing;
                    nextFrameTime=getTimer()+550;
                    say("");
                    break;
                case "prev": seek(frameNo-1);break;
                case "next": seek(frameNo+1);break;
                case "face":
                    gain("face");
                    say("已截取正脸。棕色外套、方眼镜。他好像认识这家店的人。");
                    break;
                case "shape":
                    if(frameNo==14) {gain("shadow");say("第 14 帧。手臂垂到膝盖以下。这种比例……阿宁见过吗？");}
                    else {gain("arm");say("只录到了手和腿。再往后看，能看到它的头吗？");}
                    break;
                case "look": say("这里看不出异常。可以点人物或逐帧比较右侧的卷帘门。");break;
                case "visit": case "shop": go("store");break;
                case "ask": worried=false;hint="";modal("ask");break;
                case "askFace":
                    worried=true;
                    gain("family");
                    say("“是店长陈屿的父亲。他以前总在河边拍东西。家里的事……陈叔不让我提。”");
                    break;
                case "askArm": worried=true;say("“光看这只手我也说不准。带子停在最后的时候，你看清了吗？”");break;
                case "askShadow":
                    worried=true;
                    gain("rumour");
                    say("“陈叔最近一句话总说两遍。可他只要去地下室待一会儿，就又好了。别告诉他我跟你说了。”");
                    break;
                case "stock": go("stock");break;
                case "note": case "read": gain("note");modal("note");break;
                case "photo": case "seePhoto": gain("photo");modal("photo");break;
                case "ring":
                    gain("ring");
                    say("捡到一截铜环。断口正好和研究笔记里画的一样。");
                    fadeAway(fragment,42,340);
                    break;
                case "door":
                    if(evidence.proof) {contact=false;go("lab");}
                    else say(room=="find"?"锁住了。先把纸箱搬开。":"门上挂着锁。查清录像带是谁的，再请阿宁开门。");
                    break;
                case "street": go("street");break;
                case "cat": say("门铃响了两声。它连眼皮都没抬。");break;
                case "compare": go("compare");break;
                case "warn": gain("warning");say("“别在第 14 帧停太久。你关不掉它，它已扭曲一切。” 我一眨眼，他就不见了。");fadeAway(intruder,0,345);break;
                case "board": go("board");break;

                case "finish": go("return");break;
                case "drawer": go("stow");break;
                case "touch":
                    approaching=true;
                    contact=!contact;
                    if(contact) say("陈屿握住机壳，重影消失了。“别怕……那是我爸。” 让他松手试试。");
                    else {gain("cycle");say("他一松手，轮廓又错开了。“别怕……别怕……” 机器还在影响他。");}
                    break;
                case "console": case "consoleBtn":
                    if(evidence.cycle && evidence.proof && evidence.ring && evidence.note) modal("commit");
                    else say("陈屿的身影在抖。先看清他接触机壳、再松手时会发生什么。");
                    break;
                case "link":
                    progress=0;
                    deadline=getTimer()+45000;
                    go("panel");
                    break;
                case "east": case "west": case "middle":
                    if(getTimer()>=deadline || ORDER[progress]!=id) lose("断错了回路。");
                    else if(++progress==ORDER.length) go("collapse");
                    else render();
                    break;
                case "clean": replayStart=getTimer();modal("restored");break;
                case "outside": sound("cat");go("true");break;
                case "coat": sound("static");go("black");break;
                case "restart": reset();break;
            }
        }
        private function fadeAway(item:Bitmap,rise:int,ms:int):void {
            layer.addChild(item);
            item.filters=[];
            var start:Number=item.y;
            tween(ms,function(t:Number):void {
                item.alpha=1-t;
                item.y=start-Math.round(rise*t);
                if(t==1) layer.removeChild(item);
            });
        }

        private function matchPin(id:String):void {
            var pin:String=id.substr(4);
            if(id.indexOf("old_")==0) {
                selected=pin;
                say(pin=="bridge"?"桥翻修过，找更稳定的参照物。":"在右侧现场照片里点选相同的位置。");
                return;
            }
            if(!selected) {say("先从左边录像选择一个参照物。");return;}
            if(pin!=selected || pin=="bridge") {say("没有对上。留意树根的位置和路牌的轮廓。");return;}
            selected="";
            evidence["pin"+pin]=true;
            if(evidence.pintree && evidence.pinsign) {
                gain("match");
                say("两个位置吻合。带子就是在这拍的。回去时，有人跟着我……");
            } else say("一处吻合。再核对另一个位置。");
        }
    }
}
