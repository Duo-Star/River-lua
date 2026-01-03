--[[**
 * @Name: env.lua
 * @Date: 2023-07-03 05:31:43
 * @Description: No special instructions
 *
**]]

-- load the "import" module,
-- which is use to import Java class and lua module
require "import"

-- Android base class library
-- if you don't need these, please remove them


-- Inflate the layout for this page
-- activity.setContentView(loadlayout(layout))

-- this page using the provided parameters.
-- args=...


-- TODO :
local BottomSheetDialog = luajava.bindClass "com.google.android.material.bottomsheet.BottomSheetDialog"
local MaterialCardView = luajava.bindClass "com.google.android.material.card.MaterialCardView"
local ShapeableImageView = luajava.bindClass "com.google.android.material.imageview.ShapeableImageView"
local MediaPlayer = luajava.bindClass "android.media.MediaPlayer"
local File = luajava.bindClass "java.io.File"
local LayoutTransition = luajava.bindClass "android.animation.LayoutTransition"
local BottomSheetDialog = luajava.bindClass "com.google.android.material.bottomsheet.BottomSheetDialog"
local RecyclerView = luajava.bindClass "androidx.recyclerview.widget.RecyclerView"
local StaggeredGridLayoutManager = luajava.bindClass "androidx.recyclerview.widget.StaggeredGridLayoutManager"
local Context = luajava.bindClass "android.content.Context"
local MaterialCheckBox = luajava.bindClass "com.google.android.material.checkbox.MaterialCheckBox"



show_list=function()
  dialogglayout= {
    LinearLayout,
    layout_width="match",
    layout_height="match",
    Orientation=1,
    {
      RecyclerView,
      id='recycler_view',
      layout_width="match",
      layout_height="match",
    }
  }
  dialogg=BottomSheetDialog(this)
  dialogg.setContentView(loadlayout(dialogglayout))
  --xxx.setCancelable(false)--禁用返回键
  dialogg.show()
  local list_item=
  {
    LinearLayout;
    layout_height="wrap";
    layout_width="fill";
    orientation="horizontal";
    {
      MaterialCardView,
      id="card",
      layout_margin="3dp",
      layout_width="match",
      layout_height="wrap",
      cardElevation="0dp",
      radius="5dp",
      clickable=false,
      {
        LinearLayout;
        layout_height="wrap";
        layout_width="fill";
        orientation=0;
        {
          ImageView;
          id="image";
          layout_height="50dp";
          layout_width="50dp";
          padding="5dp";
          layout_gravity="center";
          clickable=false,
        };
        {
          LinearLayout;
          layout_width="-1";
          orientation="vertical";
          {
            TextView;
            id="name";
            textSize="20dp",
            textColor="#ee424242",
            paddingTop="10dp";
            layout_width="-1";
            gravity="center|left";
          };
          {
            TextView;
            id="info";
            padding="5dp";
            layout_width="-1";
            gravity="top";
          };
        };
      }
    }
  }


  local list_data={}
  --[[
  for n=1,#list do
    list_data[n]={image="https://cdn-icons-png.flaticon.com/512/281/281761.png",
      title=list[n],
      text=getName(list[n]) or "文件夹"}
  end
--]]
  local songlist = SongList.filename
  for i=1,#songlist do
    list_data[i]={
      image="https://cdn-icons-png.flaticon.com/512/281/281761.png",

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
    
  end
  adapter.clickViewId="card"
  recycler_view.adapter=adapter
end



function more()
  import "com.google.android.material.bottomsheet.BottomSheetDialog"
  import "com.google.android.material.bottomsheet.BottomSheetBehavior"
  dialog_item=
  {FrameLayout,
    layout_width="match",
    layout_height="wrap",
    {LinearLayout,
      layout_width="match",
      layout_height="match",
      BackgroundColor="#ffffff",
      Orientation=1,
      id="d",
      layoutTransition=LayoutTransition()
      .enableTransitionType(LayoutTransition.CHANGING)
      .setDuration(LayoutTransition.CHANGE_APPEARING,400)
      .setDuration(LayoutTransition.CHANGE_DISAPPEARING,400),
      {MaterialCardView,
        layout_height="4.5dp",
        layout_width="24%w",
        layout_gravity="center",
        radius="3dp",
        cardElevation="0dp",
        cardBackgroundColor="#9E9E9E",
        layout_margin='5dp';
      },
      {MaterialCardView,
        layout_height="95dp",
        layout_width="98%w",
        layout_gravity="center",
        radius="3dp",
        cardElevation="0dp",
        cardBackgroundColor="#FFFFFFFF",
        layout_margin='5dp';
        --onClick=function()          end,
        {
          FrameLayout,--线性布局
          --orientation=0,--方向
          layout_width='fill',--宽度
          layout_height='fill',--高度
          background='#00FFFFFF',--背景颜色或图片路径
          {
            LinearLayout;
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
              --id="账户",
              onClick=function()
                --activity.newActivity("set")
              end,
              {
                ImageView;--图片控件
                src='img/icon.png';--图片路径
                layout_width='80dp';--宽度
                layout_height='80dp';--高度
                --scaleType='fitXY';--图片显示类型
                layout_gravity="center",
                id="头像",
              };
            },
            {
              TextView;
              --id="昵称",
              text="Duo Music";
              textStyle="bold",
              --paddingBottom="5dp",
              layout_gravity="center|left",
              paddingLeft="24dp",
              --textColor=textc;
              textSize="18dp";
            },
          },
          {MaterialCardView,
            layout_height="wrap",
            layout_width="wrap",
            radius="8dp",
            cardElevation="0dp",
            --cardBackgroundColor="#30B3E5FC",
            layout_margin='5dp';
            layout_gravity="center|right",
            strokeColor="#42A5F5",
            strokeWidth="1.5dp",
            onClick=function()
              activity.newActivity("duo")
            end,
            {LinearLayout,
              layout_height="wrap",
              layout_width="wrap",
              {TextView,
                text="  Website  ",
                textSize="12.5dp",
                --textStyle="bold",
                layout_gravity="center",
                padding="12dp",
                textColor="#42A5F5",
              },
            },
          },
        };
      },
      {
        TextView,--水平分割线
        layout_width="96%w",--布局宽度
        layout_height="1.5dp",--布局高度
        layout_gravity="center",--重力居中
        backgroundColor="#80bebebe",--背景色
      },
      {
        LinearLayout,
        layout_height="match",
        layout_width="fill",
        orientation="horizontal",
        gravity="center|bottom",
        layout_margin="10dp",
        layout_gravity="center",
        {
          MaterialCardView,
          elevation="0",
          radius="50dp",
          cardBackgroundColor="#1FFFFFF",
          layout_width="60dp",
          layout_height="60dp",
          cardElevation=0,
          --tooltipText="order",
          --layout_marginLeft='5dp';
          onClick=function()
            play_o=play_o+1
            po=play_o%3
            switch po
             case 0 play_o_img.setImageBitmap(loadbitmap("img/string.png"))
             case 1 play_o_img.setImageBitmap(loadbitmap("img/round.png"))
             case 2 play_o_img.setImageBitmap(loadbitmap("img/shuffle.png"))
            end
          end,
          {
            ShapeableImageView;--圆形图片
            src=play_o_img_s;--图片路径
            layout_gravity="center",
            layout_width='40dp';--布局宽度
            layout_height='40dp';--布局高度
            id="play_o_img",
            alpha=0.6,
          },
        };
        {Space,
          layout_width='17%w';--布局宽度
        },
        {
          MaterialCardView,
          elevation="0",
          radius="50dp",
          cardBackgroundColor="#1FFFFFF",
          layout_width="60dp",
          layout_height="60dp",
          cardElevation=0,
          --tooltipText="dice",
          onClick=function()
            跳转歌曲目录(math.random(1,歌曲总数))
            消失()
            cen_col.BackgroundColor=(ran颜色())
            dialogg.dismiss()
            --跳转歌曲目录(1)
            --跳转歌曲目录(歌曲总数)
          end,
          {
            ShapeableImageView;--圆形图片
            src='img/dice.png';--图片路径
            layout_gravity="center",
            layout_width='40dp';--布局宽度
            layout_height='40dp';--布局高度
            alpha=0.6,
          },
        },
        {Space,
          layout_width='17%w';--布局宽度
        },
        {
          MaterialCardView,
          elevation="0",
          radius="50dp",
          cardBackgroundColor="#1FFFFFF",
          layout_width="60dp",
          layout_height="60dp",
          cardElevation=0,
          --tooltipText="Explore",
          onClick=function()
            activity.newActivity("explore")
          end,
          {
            ShapeableImageView;--圆形图片
            src='img/explore.png';--图片路径
            layout_gravity="center",
            layout_width='40dp';--布局宽度
            layout_height='40dp';--布局高度
            alpha=0.6,
          },
        },
      },

      {MaterialCardView,
        layout_height="50dp",
        layout_width="90%w",
        layout_gravity="center",
        radius="2dp",
        cardElevation="0dp",
        cardBackgroundColor="#FFFFFFFF",
        --layout_margin='10dp';
        onClick=function()
        end,
        {
          FrameLayout,--线性布局
          --orientation=0,--方向
          layout_width='fill',--宽度
          layout_height='fill',--高度
          background='#00FFFFFF',--背景颜色或图片路径
          {
            TextView;
            id="_t2",
            text="显示歌词";
            --paddingBottom="5dp",
            layout_gravity="center|left",
            paddingLeft="15dp",
            paddingRight="50dp",
            --padding="5dp",
            --textColor=textc;
            textSize="18dp";
          },
          {
            MaterialCheckBox,--复选框
            layout_gravity="center|right",
            id="显示歌词开关",
            onClick=function()
              show_lyric=not(show_lyric)
              lyricc.setText("")
            end,
          },
        },
      },
    },
  }

  dialog_view=loadlayout(dialog_item)
  import "com.google.android.material.bottomsheet.BottomSheetDialog"
  import "com.google.android.material.bottomsheet.BottomSheetBehavior"
  mBottomSheetDialog = BottomSheetDialog(activity);
  mBottomSheetDialog.setContentView(dialog_view);
  parent = dialog_view.getParent();
  parent.setBackgroundResource(android.R.color.transparent);
  mBehavior = BottomSheetBehavior.from(parent);
  mBehavior.setPeekHeight(0.5 * activity.getHeight());
  mBottomSheetDialog.show();
end

function Permission()
  function requestPermissions(permissions)
    local ActivityCompat = luajava.bindClass "androidx.core.app.ActivityCompat"
    return ActivityCompat.requestPermissions(activity, permissions, 10);
  end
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
    end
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
  --发起请求
  --检查权限
  function checkPermission(permission)
    return 0==activity.checkSelfPermission(permission)
  end
  --单纯检查一下有没有指定权限
  local flag = checkPermission(Manifest.permission.READ_EXTERNAL_STORAGE)
  --print("READ_EXTERNAL_STORAGE检查结果"..tostring(flag))
end