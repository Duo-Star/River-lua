require "import"
import "android.os.*"
import "android.view.*"
import "android.widget.*"
import "android.graphics.*"
import 'android.content.*'
import "java.io.*"
import "android.net.Uri"
import "com.google.android.material.bottomsheet.BottomSheetDialog"
import "com.google.android.material.bottomsheet.BottomSheetBehavior"

--##############################
--纯粹为了高亮
function DuoCircularSlider() end
function cjson() end
function Player() end
function Img() end
function River() end
--##############################

local FusionUtil = luajava.bindClass "net.fusionapp.core.util.FusionUtil"
local android_R = luajava.bindClass "android.R"
local MaterialCardView = luajava.bindClass "com.google.android.material.card.MaterialCardView"
local ShapeableImageView = luajava.bindClass "com.google.android.material.imageview.ShapeableImageView"
local MediaPlayer = luajava.bindClass "android.media.MediaPlayer"
local File = luajava.bindClass "java.io.File"
local LayoutTransition = luajava.bindClass "android.animation.LayoutTransition"
local BottomSheetDialog = luajava.bindClass "com.google.android.material.bottomsheet.BottomSheetDialog"
local RecyclerView = luajava.bindClass "androidx.recyclerview.widget.RecyclerView"
local StaggeredGridLayoutManager = luajava.bindClass "androidx.recyclerview.widget.StaggeredGridLayoutManager"
local Ticker = luajava.bindClass "com.androlua.Ticker"
local ObjectAnimator = luajava.bindClass "android.animation.ObjectAnimator"
local LayoutTransition = luajava.bindClass "android.animation.LayoutTransition"
local BottomSheetDialog = luajava.bindClass "com.google.android.material.bottomsheet.BottomSheetDialog"
local RecyclerView = luajava.bindClass "androidx.recyclerview.widget.RecyclerView"
local StaggeredGridLayoutManager = luajava.bindClass "androidx.recyclerview.widget.StaggeredGridLayoutManager"
local Context = luajava.bindClass "android.content.Context"
local MaterialCheckBox = luajava.bindClass "com.google.android.material.checkbox.MaterialCheckBox"
local Snackbar = luajava.bindClass "com.google.android.material.snackbar.Snackbar"
local MaterialButton = luajava.bindClass "com.google.android.material.button.MaterialButton"
local Http = luajava.bindClass "com.androlua.Http"
local cjson=import"cjson"



local River={
  Author={
    Name="Duo",
    Age=16,
    QQ=113530014,
    WebSite="https://h5.clewm.net/?url=qr61.cn/oA1YZf/qbqfiWk"
  },
  Story=
  [[River  音乐本该是简单的
极简本地音乐播放器 by Duo
我非常喜欢听歌, 尤其是纯音乐, 幻想着用着自己做的音乐软件, 随机一首, 把手机放在兜里, 骑着自行车在公园里四处疯跑~
从2022年8月29日开始, 我逐步构建此项目, 那时候它叫 Duo Music.
初代版本的页面非常简陋, 代码也是东拼西凑, 一坨屎山😂

思来想去, 
]],
  Lay=nil,


}--

local Img={ --图片们
  music="img/music.png",
  play="img/play.png",
  pause="img/pause.png",
  album="img/album.png",
  round="img/round.png",
  random="img/random.png",
  line="img/line.png",

}

local Mode={ --播放模式
  random="random",
  round="round",
  line="line",
  this=nil,
  change=function() end,

}

local Player = MediaPlayer() --音频播放器
local dt = 50 --刷新间隔
local t = 0 --时间
local int = 0 --
local v_p = 0 --进度条速度
local x_p = 0 --进度条位移
local musicNum --音乐总数
local LN_btn = false --上下曲按钮显示
local Dialog = nil --对话框
local DialogLay={}
local lyric_T = "" --歌词文本table
local T="" --当前歌词文本
local ticker_ = Ticker() --计时器
ticker_.Period = dt
ticker_.onTick = function() up() end


--导入一些模块
import "class" --Class
import "nature" --Nature
import "slider" --DuoCircularSlider



--一些函数
function dp2px(i) return i*activity.resources.displayMetrics.scaledDensity+.5 end
function circ(c,r) return GradientDrawable().setShape(0).setColor(c).setCornerRadius(r) end
function Copy(内容) activity.getSystemService(Context.CLIPBOARD_SERVICE).setText(tostring(内容)) end
function printd(a) return print(dump(a)) end

function Snack(str)--蛇
  local parent=rootLay
  local duration=Snackbar.LENGTH_SHORT
  Snackbar.make(parent,str, duration)
  --.setActionTextColor(Color.parseColor("#0D47A1"))
  --.setAction("OK",{onClick=function() print("OK") end})
  .show()
end


function save(key,str)--保存数据
  local name="River"
  local sp = activity.getSharedPreferences(name, Context.MODE_PRIVATE)
  local sped = sp.edit().putString(key,str).commit()
end


function read(key)--读取数据
  local name="River"
  local sp = activity.getSharedPreferences(name, Context.MODE_PRIVATE)
  return sp.getString(key,"")
end



function getLyric(keywords)--获得歌词
  local keywords=keywords or "Normal No More"
  local url="http://cloud-music.pl-fe.cn/search?keywords="..keywords
  Http.get(url,function(a,b)
    if a==200 then
      local b=cjson.decode(b)
      --Copy(dump(b))
      --print(dump(b))
      local id= (tointeger(b.result.songs[1].id))
      local musicurl="http://music.163.com/song/media/outer/url?id="..id..".mp3"
      local url="http://music.163.com/api/song/media?id="..id
      Http.get(url,function(a,b)
        if a==200 then
          local b=cjson.decode(b)
          lyric_T=b.lyric
          --printd(lyric_T)
        end
      end)
    end
  end)
end


function formatTime(time)--时间转换
  local min,sec=0,0
  sec=math.floor(time/1000)
  if(sec>=60) then
    min=math.floor(sec/60)
    sec=math.floor(sec%60)
  end
  if min<10 then min="0"..min end
  if sec<10 then sec="0"..sec end
  return min..":"..sec
end
--print(formatTime(60000))

function ms2minsec(t)--专门为了索引歌词的时间转换
  local s=t/1000
  local sec=tointeger(s%60)
  if sec<10 then
    sec="0"..sec
  end
  local min=tointeger(s//60)
  if min<10 then
    min="0"..min
  end
  return min..":"..sec
end


function seeLyric()--看见歌词
  local ms=ms2minsec(Player.getCurrentPosition()-100)--歌词时延
  if lyric_T == nil then
    T="No Lyrics"
   else
    local lyr=string.match(lyric_T,ms.."(.-)\n")
    if lyr != null then
      T=string.gsub(lyr,"(.-)]","")
      --print(歌词)
      lyricc.setText(T)
     else
      T=("")
    end
  end
end

function getWay()
  if activity.getWidth()>activity.getHeight() then--横屏情况
    return 0
   else--竖屏情况
    return 1
  end
end
--屏幕方向判断
currentOrientation=activity.resources.configuration.orientation
oldOrientation=currentOrientation
luajava.override(OrientationListener,{
  onOrientationChanged=function(_,orientation)
    currentOrientation=activity.resources.configuration.orientation
    if currentOrientation~=oldOrientation
      getWay()
    end
    oldOrientation=currentOrientation
  end
}).enable()
--初始化判断屏幕方向
getWay()

River.Lay=loadlayout
{ LinearLayout,
  layout_width=-1,
  layout_height=-1,
  gravity=17, orientation=1,id="rootLay",
  {
    DrawerLayout;--侧滑布局
    id='drawerLayout',
    layout_width='fill',
    layout_height='fill',
    background='#FFFFFF',
    --主页布局
    { FrameLayout,
      layout_width="fill",
      layout_height="fill",
      id="root",
      { MarText,
        layout_margin="5dp",paddingBottom="15dp",paddingTop="10dp", paddingLeft="10dp",
        layout_marginRight="50dp", layout_marginLeft="50dp",layout_gravity='center|top',
        text="River",id="title",
        textStyle="bold",textSize="22sp",ellipsize='marquee'; singleLine=true;
      },
      { MaterialCardView,
        layout_height="40dp",
        layout_width="40dp",
        radius="80dp",
        cardElevation="0dp",
        layout_margin='10dp';
        layout_gravity="top|right",
        onClick=function()
          more()
        end,
        { ShapeableImageView,
          src=Img.album,
          layout_gravity="center",
          layout_width='25dp',
          layout_height='25dp',
        },
      },
      { DuoCircularSlider,
        id="slider",
        layout_width="250dp",
        layout_height="250dp",
        padding="24dp",
        layout_gravity="center",
        thumbSize=25,
        borderThickness=24,
      },
      {MaterialCardView,
        layout_width="160dp", layout_height="160dp",
        cardElevation="0dp", cardBackgroundColor="#FFC1E5FF",
        radius="100dp",layout_margin="3dp", layout_gravity="center",
        id="cen_btn",
        onClick=function()
          if activity.getSharedData("currentMusic") ~= nil then
            if LN_btn==true then
              DisAppear()
             else
              Appear()
            end
          end
          onC()
        end,
        { ShapeableImageView,
          src=Img.play,
          layout_width='50dp',
          layout_height='50dp',
          layout_gravity='center',
          id="play_img",
        },
      },
      { LinearLayout,
        layout_height="match",
        layout_width="fill",
        orientation="horizontal",
        gravity="center|bottom",
        layout_marginBottom="5%h",
        layout_gravity="center",
        { MaterialCardView,
          elevation="0",
          radius="50dp",
          cardBackgroundColor="#1FFFFFF",
          layout_width="70dp",
          layout_height="70dp",
          cardElevation=0,
          tooltipText="上一曲",
          id="OnLast_button",
          onClick=function()
            OnLast()
            DisAppear()
          end,
          { ShapeableImageView;--圆形图片
            src='img/to_left.png';--图片路径
            layout_gravity="center",
            layout_width='40dp';--布局宽度
            layout_height='40dp';--布局高度
          },
        };
        {Space,
          layout_gravity="center",
        },
        { MaterialCardView,
          elevation="0",
          radius="50dp",
          cardBackgroundColor="#1FFFFFF",
          layout_width="70dp",
          layout_height="70dp",
          cardElevation=0,
          tooltipText="下一曲",
          id="OnNext_button",
          onClick=function()
            OnNext()
            DisAppear()
          end,
          { ShapeableImageView;--圆形图片
            src='img/to_right.png';--图片路径
            layout_gravity="center",
            layout_width='40dp';--布局宽度
            layout_height='40dp';--布局高度
          },
        },
      },
      {
        LinearLayout,
        layout_width="match",
        layout_height="wrap",
        Orientation=1,
        layout_margin="10dp",
        layout_gravity='center|bottom';
        layoutTransition=LayoutTransition()
        .enableTransitionType(LayoutTransition.CHANGING),
        { MarText,
          layout_margin="5dp",
          layout_marginRight="50dp",
          layout_marginLeft="50dp",
          --text="I don't want to normal no more",
          textStyle="bold",
          paddingBottom="15dp",
          layout_gravity='center|bottom';--对齐方式
          paddingTop="10dp",
          paddingLeft="10dp",
          --textColor=primaryc,
          id="lyricc",
          textSize="18sp",
          ellipsize='marquee';
          singleLine=true;
        },
      },

    },
    { LinearLayout,
      layout_gravity='left',
      Orientation=1,
      layout_width='35%w',
      layout_height='fill',
      BackgroundColor="#FFFFFFFF",
      id="L_Drawer",
    },
    { LinearLayout,
      layout_gravity='right',
      Orientation=1,
      layout_width='45%w',
      layout_height='fill',
      BackgroundColor="#FFFFFFFF",
      { MaterialCardView,
        elevation="0",
        radius="5dp",
        cardBackgroundColor="#1FFFFFF",
        layout_width="fill",
        layout_height="300dp",
        layout_margin="30dp",
        layout_marginTop="10dp",
        layout_marginBottom="10dp",
        cardElevation=0,
        tooltipText="Img",
        onClick=function() end,
        { ImageView;
          src='img/'..random(1,8)..'.jpg';--图片路径
          layout_gravity="center",
          alpha=0.8,
          layout_width='40%w',--布局宽度
          layout_height='40%w';--布局高度
        },
      },
      {TextView,
        text="哈哈, 来听歌了? 点那个骰子, 试试运气~",
        layout_gravity='center',
        textStyle="bold",
        textSize="18sp",
      },
      { LinearLayout,
        gravity='bottom',
        Orientation=1,
        layout_width='fill',
        layout_height='fill',
        BackgroundColor="#FFFFFFFF",
        id="R_Drawer",
      },

    },
  },
}
activity.setContentView(River.Lay)

function Appear()--出现上下曲按钮
  if LN_btn==false then
    LN_btn=true
    OnNext_button.setVisibility(View.VISIBLE)
    al1=ObjectAnimator.ofFloat(OnNext_button,"alpha",{0,0.8,1}).setDuration(700).start()
    OnLast_button.setVisibility(View.VISIBLE)
    al1=ObjectAnimator.ofFloat(OnLast_button,"alpha",{0,0.8,1}).setDuration(700).start()
  end
end
function DisAppear()--消失上下曲按钮
  if LN_btn==true then
    LN_btn=false
    al1=ObjectAnimator.ofFloat(OnNext_button,"alpha",{1,0.2,0}).setDuration(500).start()
    al1=ObjectAnimator.ofFloat(OnLast_button,"alpha",{1,0.2,0}).setDuration(500).start()
    task(1000,function() OnLast_button.setVisibility(View.INVISIBLE) OnNext_button.setVisibility(View.INVISIBLE) end)
  end
end
OnNext_button.setVisibility(View.INVISIBLE)
OnLast_button.setVisibility(View.INVISIBLE)


function setTitle(str)--设置标题
  title.text=str..""
end

function setImg(id, img)--加载图片
  id.setImageBitmap(loadbitmap(img))
end

function getMode()--获得播放模式
  return read("Mode")
end

function setMode(i)--设置播放模式
  return save("Mode", i)
end


function onC()--中心按钮点击
  if activity.getSharedData("currentMusic") ~= nil then
    if Player.isPlaying() then
      Player.pause()
      setImg(play_img, Img.play)
     else
      Player.start()
      setImg(play_img, Img.pause)
    end
   else
    RanMusic()
  end
end


slider.onSlide_stop=function(view,pos)
  --停止滑动时跳转
  if activity.getSharedData("currentMusic") ~= nil then
    if Player.isPlaying() then
      local cur=slider.getProgress()*Player.getDuration()
      v_p=0
      int=slider.getProgress()
      x_p=int
      Player.seekTo(cur)
     else
      Player.start()
      setImg(play_img, Img.pause)
      local cur=slider.getProgress()*Player.getDuration()
      v_p=0
      int=slider.getProgress()
      x_p=int
      Player.seekTo(cur)
    end
   else
    Snack("")
  end
end


cen_btn.onLongClick=function()--长按打开音乐列表
  if SongList then
    if getWay()==1 then
      show_list()
     else
      drawerLayout.openDrawer(3)
    end
    init_list()
   else
    Snack("扫描本地音乐时出错")
  end
end


function QueryAllMusic(source)--获取所有本地音乐
  local MusicTable = {album = {},artist = {},duration = {},filepath = {},filename = {},songname = {},}
  import "android.provider.MediaStore"
  local cursor =this.getContentResolver().query(MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, null,null,null,MediaStore.Audio.Media.DEFAULT_SORT_ORDER)
  if cursor.moveToFirst() then
    while cursor.moveToNext() do
      local ALBUM = cursor.getString(cursor.getColumnIndex(MediaStore.Audio.Media.ALBUM))--专辑
      local ARTIST = cursor.getString(cursor.getColumnIndex(MediaStore.Audio.Media.ARTIST))--歌手
      local DURATION = cursor.getLong(cursor.getColumnIndex(MediaStore.Audio.Media.DURATION))--长度
      local TITLE = cursor.getString(cursor.getColumnIndex(MediaStore.Audio.Media.TITLE))--歌名
      local DATA = cursor.getString(cursor.getColumnIndex(MediaStore.Audio.Media.DATA))--文件路径
      local DISPLAY_NAME = cursor.getString(cursor.getColumnIndex(MediaStore.Audio.Media.DISPLAY_NAME))--文件名称
      if ARTIST=="<unknown>" then ARTIST="未知" end
      if DURATION>30000 and tostring(DISPLAY_NAME):find(".m4a")==nil then
        table.insert(MusicTable.album,ALBUM)--专辑
        table.insert(MusicTable.filepath,DATA)--文件路径
        table.insert(MusicTable.artist,ARTIST)--歌手名
        table.insert(MusicTable.songname,TITLE)--歌名
        table.insert(MusicTable.duration,DURATION)--长度
        table.insert(MusicTable.filename,DISPLAY_NAME)--文件名
      end
    end
  end
  return MusicTable
end

function onKeyDown(code)--物理按键
  --print(code)
  if code == 4 then--退出活动
    ticker_.stop()
    Player.stop()
    Player.release()
  end
end


function up()--更新进度显示
  t=t+dt
  if t%1000==0 then
    int= Player.getCurrentPosition()/Player.getDuration()
  end
  v_p=(int-x_p)*6
  x_p=x_p+v_p*dt/1000
  slider.setProgress(x_p)
  seeLyric()
end


function PlayerMusic(path)--播放音乐
  path=tostring(path)
  if ticker_.isRun() then
   else
    ticker_.start()
  end
  Player.reset()
  .setDataSource(path)
  .prepare()
  .start()
  .setOnPreparedListener({
    onPrepared=function()--音乐准备完毕

    end
  })
  local int = activity.getSharedData("currentMusic")
  setImg(play_img, Img.pause)
  setTitle(SongList.songname[int])
  getLyric(SongList.songname[int])
end


function OnNext()--下一首
  local int = activity.getSharedData("currentMusic")
  if int+1==musicNum then
    int=1
   else
    int=int+1
  end
  activity.setSharedData("currentMusic",int)
  PlayerMusic(SongList.filepath[int])
end


function OnLast()--上一首
  local int = activity.getSharedData("currentMusic")
  if int-1==0 then
    int=musicNum
   else
    int=int-1
  end
  activity.setSharedData("currentMusic",int)
  PlayerMusic(SongList.filepath[int])
end


function RoundMusic()--单曲循环
  local int = activity.getSharedData("currentMusic")
  activity.setSharedData("currentMusic",int)
  PlayerMusic(SongList.filepath[int])
end


function RanMusic()--随机一首
  local int=math.random(1,musicNum)
  activity.setSharedData("currentMusic",int)
  PlayerMusic(SongList.filepath[int])
  return true
end


Player.setOnCompletionListener({
  onCompletion=function()--音乐播放完成回调
    local int = activity.getSharedData("currentMusic")
    local mode=getMode()
    switch mode
     case Mode.round
      RoundMusic()
     case Mode.random
      RanMusic()
     case Mode.line
      OnNext()
    end
  end
})


function init()--初始化
  if Permission() then
    SongList = QueryAllMusic()
    activity.setSharedData("currentMusic",nil)
    musicNum=#SongList.filepath--歌曲总数
    if getMode()=="" then
      setMode(Mode.line)
      Mode.this=Mode.line
     else
      Mode.this=getMode()
    end
   else
    Snack("权限不足")
  end
end


task(100,init)--启动初始化

DialogLay.list=
{ LinearLayout,
  layout_width="fill",
  layout_height="fill",
  Orientation=1,
  { RecyclerView,
    id='recycler_view',
    layout_width="fill",
    layout_height="fill",
  }
}
L_Drawer.addView(loadlayout(DialogLay.list))



DialogLay.more=
{ FrameLayout,
  layout_width="fill",
  layout_height="wrap",
  { LinearLayout,
    layout_width="fill",
    layout_height="match",
    BackgroundColor="#ffffff", Orientation=1,
    --layoutTransition=LayoutTransition() .enableTransitionType(LayoutTransition.CHANGING) .setDuration(LayoutTransition.CHANGE_APPEARING,400) .setDuration(LayoutTransition.CHANGE_DISAPPEARING,400),
    {MaterialCardView,
      layout_height="95dp",
      layout_width="fill",
      layout_gravity="center",
      radius="3dp",
      cardElevation="0dp",
      cardBackgroundColor="#FFFFFFFF",
      layout_margin='10dp';
      { FrameLayout,--线性布局
        layout_width='fill',--宽度
        layout_height='fill',--高度
        background='#00FFFFFF',--背景颜色或图片路径
        { LinearLayout;
          layout_width="fill";
          orientation=0;
          BackgroundColor=0x0,
          layout_height="fill";
          {MaterialCardView,
            layout_width='80dp';--宽度
            layout_height='80dp';--高度
            layout_gravity="center|left",
            radius="50dp",
            cardElevation="0dp",
            cardBackgroundColor="#FFFFFFFF",
            layout_margin='5dp';
            onClick=function()
              --activity.newActivity("set")

            end,
            { ImageView;
              src='img/icon.png',
              layout_width='80dp',
              layout_height='80dp',
              layout_gravity="center",
            };
          },
          { TextView;
            text="River";
            textStyle="bold",
            layout_gravity="center|left",
            paddingLeft="24dp",
            textSize="18dp";
          },
        },
        { MaterialCardView,
          layout_height="wrap",
          layout_width="wrap",
          radius="6dp",
          cardElevation="0dp",
          --cardBackgroundColor="#30B3E5FC",
          layout_margin='5dp';
          layout_gravity="center|right",
          strokeColor="#42A5F5",
          strokeWidth="1.5dp",
          onClick=function()
            local url="http://qr61.cn/oA1YZf/qy4wwcN"
            local viewIntent = Intent("android.intent.action.VIEW",Uri.parse(url))
            activity.startActivity(viewIntent)
          end,
          { LinearLayout,
            layout_height="wrap",
            layout_width="wrap",
            { TextView,
              text="  Website  ",
              textSize="12.5dp",
              --textStyle="bold",
              layout_gravity="center",
              padding="12dp",
              textColor="#42A5F5",
            },
          },
        },
      },
    },
    { TextView,--水平分割线
      layout_width="96%w",--布局宽度
      layout_height="1.5dp",--布局高度
      layout_gravity="center",--重力居中
      backgroundColor="#80bebebe",--背景色
    },
    { LinearLayout,
      layout_height="match",
      layout_width="fill",
      orientation="horizontal",
      gravity="center|bottom",
      layout_margin="10dp",
      layout_gravity="center",
      { MaterialCardView,
        elevation="0",
        radius="50dp",
        cardBackgroundColor="#1FFFFFF",
        layout_width="60dp",
        layout_height="60dp",
        cardElevation=0,
        tooltipText="Order",
        --layout_marginLeft='5dp';
        onClick=function()
          --Dialog.dismiss()
          Mode.change()
        end,
        { ShapeableImageView;--圆形图片
          src=play_o_img_s;--图片路径
          layout_gravity="center",
          layout_width='40dp';--布局宽度
          layout_height='40dp';--布局高度
          id="play_order_img",
          alpha=0.6,
        },
      },
      {Space,
        layout_width='10%h',
      },
      {
        MaterialCardView,
        elevation="0",
        radius="50dp",
        cardBackgroundColor="#1FFFFFF",
        layout_width="60dp",
        layout_height="60dp",
        cardElevation=0,
        tooltipText="Dice",
        onClick=function()
          RanMusic()
          Snack("摇摇骰子")
          if getWay()==1 then
            Dialog.dismiss()
           else
            drawerLayout.closeDrawer(5)
          end
        end,
        {
          ShapeableImageView,
          src='img/dice.png',
          layout_gravity="center",
          layout_width='40dp',
          layout_height='40dp',
          alpha=0.6,
        },
      },
      {Space,
        layout_width='10%h',
      },
      {
        MaterialCardView,
        elevation="0",
        radius="50dp",
        cardBackgroundColor="#1FFFFFF",
        layout_width="60dp",
        layout_height="60dp",
        cardElevation=0,
        tooltipText="Explore",
        onClick=function()
          activity.newActivity("explore")
        end,
        { ShapeableImageView;--圆形图片
          src='img/explore.png';--图片路径
          layout_gravity="center",
          layout_width='40dp';--布局宽度
          layout_height='40dp';--布局高度
          alpha=0.6,
        },
      },
    },
  },
}
R_Drawer.addView(loadlayout(DialogLay.more))


function show_list()--显示音乐歌单
  Dialog=BottomSheetDialog(this)
  Dialog.setContentView(loadlayout(DialogLay.list))
  --xxx.setCancelable(false)--禁用返回键
  Dialog.show()
end

function init_list()
  local list_item=
  { LinearLayout;
    layout_height="wrap";
    layout_width="fill";
    orientation="horizontal";
    { MaterialCardView,
      id="card",
      layout_margin="3dp",
      layout_width="fill",
      layout_height="wrap",
      cardElevation="0dp",
      radius="5dp",
      clickable=false,
      { LinearLayout;
        layout_height="wrap";
        layout_width="fill";
        orientation=0;
        { ImageView;
          id="image";
          src="img/music.png",
          layout_height="50dp";
          layout_width="50dp";
          padding="5dp";
          layout_gravity="center";
          clickable=false,
        };
        { LinearLayout;
          layout_width="-1";
          orientation="vertical";
          { MarText;
            id="name";
            textSize="20dp",
            textColor="#ee424242",
            paddingTop="10dp";
            layout_width="-1";
            gravity="center|left";
            ellipsize='marquee';
            singleLine=true;
          };
          { MarText;
            id="info";
            padding="5dp";
            layout_width="-1";
            gravity="top";
            ellipsize='marquee';
            singleLine=true;
          };
        };
      }
    }
  }
  local list_data={}
  local songlist = SongList.filename
  for i=1,#songlist do
    list_data[i]={
      -- image="img/musnote.png",
      info=SongList.artist[i].." - " ,
      name=songlist[i],
      path=tostring(i)
    }
  end
  recycler_view.layoutManager=StaggeredGridLayoutManager(1,StaggeredGridLayoutManager.VERTICAL)
  local adapter=LuaRecyclerAdapter(activity,list_data,list_item)
  adapter.onItemClick = function(adapter, itemView, view, position)
    local int = tointeger(list_data[position+1].path)
    --print(int)
    activity.setSharedData("currentMusic",int)
    PlayerMusic(SongList.filepath[int])
    if getWay()==1 then
      Dialog.dismiss()
     else
      drawerLayout.closeDrawer(3)
    end
  end
  adapter.clickViewId="card"
  recycler_view.adapter=adapter
end


function more()--显示设置
  if getWay()==1 then
    Dialog = BottomSheetDialog(activity)
    Dialog.setContentView(loadlayout(DialogLay.more))
    Dialog.show()
   else
    drawerLayout.openDrawer(5)
  end
  if getMode()== Mode.line then
    setImg(play_order_img,Img.line)
   elseif getMode()== Mode.round then
    setImg(play_order_img,Img.round)
   elseif getMode()== Mode.random then
    setImg(play_order_img,Img.random)
   else
    print("error")
  end
  Mode.change=function()
    if getMode()== Mode.line then
      setMode(Mode.round)
      setImg(play_order_img,Img.round)
      Snack("单曲")
     elseif getMode()== Mode.round then
      setMode(Mode.random)
      setImg(play_order_img,Img.random)
      Snack("随机")
     elseif getMode()== Mode.random then
      setMode(Mode.line)
      setImg(play_order_img,Img.line)
      Snack("列表")
     else
      print("error")
    end
  end
end

--重新加载当前activity
function recreate()
  activity.finish();
  activity.startFusionActivity(activity.getLoader().getPageName());
  activity.overridePendingTransition(android_R.anim.fade_in,android_R.anim.fade_out);
end

function Permission()
  function requestPermissions(permissions)
    local ActivityCompat = luajava.bindClass "androidx.core.app.ActivityCompat"
    return ActivityCompat.requestPermissions(activity, permissions, 10);
  end
  --示例
  --要申请的权限列表，请写成常量以免自己写错
  --所有的权限常量定义在Manifest的内部类permission里，写法如下
  local Manifest = luajava.bindClass "android.Manifest"
  --以储存权限为例
  local requirePermissions =
  {
    Manifest.permission.READ_EXTERNAL_STORAGE,
    Manifest.permission.WRITE_EXTERNAL_STORAGE
  }
  --申请权限的回调在这里执行
  onRequestPermissionsResult=function(requestCode, permissions, grantResults)
    local PackageManager = luajava.bindClass "android.content.pm.PackageManager"
    --判断是不是自己的权限申请，这里的10就是上面requestPermissions中写的10
    if requestCode==10 then
      local count = 0
      for i=0,#permissions-1 do
        if grantResults[i] == PackageManager.PERMISSION_GRANTED then
          --print(permissions[i].."权限通过")
          count = count + 1
         else
          --print(permissions[i].."权限拒绝")
        end
      end
      --print("申请了"..#permissions.."个权限，通过了"..count.."个权限")
      if count==#requirePermissions and read("PermissionOK")=="" then
        save("PermissionOK","T")
        recreate()
      end
    end
  end

  --发起请求
  requestPermissions(requirePermissions)
  --检查权限
  function checkPermission(permission)
    return 0==activity.checkSelfPermission(permission)
  end
  --单纯检查一下有没有指定权限
  local flag = checkPermission(Manifest.permission.READ_EXTERNAL_STORAGE)
  --print("READ_EXTERNAL_STORAGE检查结果"..tostring(flag))
  return flag
end