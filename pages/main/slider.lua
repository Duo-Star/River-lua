DuoCircularSlider=class{
  extends=View,
  fields={
    ThumbX=_NIL,
    ThumbY=_NIL,
    mCircleCenterX=_NIL,
    mCircleCenterY=_NIL,
    mCircleRadius=_NIL,
    mThumbImage=_NIL,
    mPadding=_NIL,
    mThumbSize=48,
    mThumbColor=0xff2196f3,--球体颜色
    mpathColor=0xbb2196f3,--划过轨道颜色
    mBorderColor=0x332196f3,--整体轨道浅色
    mBorderGradientColors={},
    mBorderThickness=24,
    mStartAngle=math.pi/2,
    mAngle=math.pi/2,
    toroll=_NIL,
    toroll_=_NIL,
    mIsThumbSelected=false,
    mPaint=Paint(),
    mGradientShader=_NIL,
    onSliderMoved=function(view,pos) end,
    onSlide_stop=function(view,pos) end,
  },
  init=function(view)
    view.toroll=function(w)
      if w>0 and w<=pi/2 then
        return -(deg(w)-90)
       else
        return -deg(w)+270+180
      end
    end
    view.toroll_=function(w)
      if w>0 and w<=90 then
        return (rad(-w+90))
       else
        return -rad(w-270-180)

      end
    end
    local padding
    if Build.VERSION.SDK_INT>=17 then
      local all=view.getPaddingLeft()+view.getPaddingRight()+view.getPaddingBottom()+view.getPaddingTop()+view.getPaddingEnd()+view.getPaddingStart()
      padding=all/6
     else
      padding=(view.getPaddingLeft()+view.getPaddingRight()+view.getPaddingBottom()+view.getPaddingTop())/4
    end
    view.setPadding(padding)
    view.post(function()
      local w,h=view.width,view.height
      local smallerDim=w>h and h or w
      local largestCenteredSquareLeft=(w-smallerDim)/2
      local largestCenteredSquareTop=(h-smallerDim)/2
      local largestCenteredSquareRight=largestCenteredSquareLeft+smallerDim
      local largestCenteredSquareBottom=largestCenteredSquareTop+smallerDim
      view.mCircleCenterX=largestCenteredSquareRight/2+(w-largestCenteredSquareRight)/2
      view.mCircleCenterY=largestCenteredSquareBottom/2+(h-largestCenteredSquareBottom)/2
      view.mCircleRadius=smallerDim/2-view.mBorderThickness/2-view.mPadding
      if #view.mBorderGradientColors>0 then
        view.mGradientShader=SweepGradient(view.mCircleRadius,view.mCircleRadius,view.mBorderGradientColors,nil)
      end
      view.update()
    end)
    view.onTouch=function(_,event)
      switch event.getAction()
       case MotionEvent.ACTION_UP
        view.onSlide_stop(view,view.getProgress)
        view.getParent().requestDisallowInterceptTouchEvent(false)
        view.mIsThumbSelected=false
       case MotionEvent.ACTION_DOWN
        local x=event.getX()
        local y=event.getY()
        view.getParent().requestDisallowInterceptTouchEvent(true)
        view.mIsThumbSelected=true
        view.updateSliderState(x,y)
       case MotionEvent.ACTION_MOVE
        if view.mIsThumbSelected then
          local x=event.getX()
          local y=event.getY()
          view.updateSliderState(x,y)
        end
      end
      return true
    end
  end,
  methods={
    setStartAngle=function(view,startAngle)
      view.mStartAngle=startAngle
      return view
    end,
    setAngle=function(view,angle)
      view.mAngle=angle
      return view
    end,
    setProgress=function(view,progress)
      view.mAngle=view.toroll_(progress*360)
      view.update()
      return view
    end,
    getProgress=function(view,_)
       return view.toroll(view.mAngle)/360
    end,
    setThumbSize=function(view,thumbSize)
      view.mThumbSize=thumbSize
      return view
    end,
    setBorderThickness=function(view,circleBorderThickness)
      view.mBorderThickness=circleBorderThickness
      return view
    end,
    setBorderColor=function(view,color)
      view.mBorderColor=color
      return view
    end,
    setpathColor=function(view,color)
      view.mpathColor=color
      return view
    end,
    setBorderGradientColors=function(view,colors)
      view.mBorderGradientColors=colors
    end,
    setThumbImage=function(view,drawable)
      view.mThumbImage=drawable
      return view
    end,
    setThumbColor=function(view,color)
      view.mThumbColor=color
      return view
    end,
    setPadding=function(view,padding)
      view.mPadding=padding
      return view
    end,
    update=function(view)
      --
      view.setBackground(LuaDrawable(function(canvas,paint,drawable)
        paint.setColor(view.mBorderColor)
        paint.setStyle(Paint.Style.STROKE)
        paint.setStrokeWidth(10 )--view.mBorderThickness)
        paint.setAntiAlias(true)
        if view.mGradientShader then
          paint.setShader(view.mGradientShader)
        end

        canvas.drawCircle(view.mCircleCenterX,view.mCircleCenterY,view.mCircleRadius,paint)
        view.ThumbX=(view.mCircleCenterX+view.mCircleRadius*math.cos(view.mAngle))
        view.ThumbY=(view.mCircleCenterY-view.mCircleRadius*math.sin(view.mAngle))
        paint.setColor(view.mpathColor)

        oval = RectF( view.mCircleCenterX-view.mCircleRadius, view.mCircleCenterY-view.mCircleRadius, view.mCircleRadius+ view.mCircleCenterX,view.mCircleRadius+ view.mCircleCenterY);
        --canvas.drawArc(oval,-90,-(deg(view.mAngle)-90),false,paint);
        --canvas.drawArc(oval,-90,-deg(view.mAngle)+270+180,false,paint);

        canvas.drawArc(oval,-90,view.toroll(view.mAngle),false,paint);

        if view.mThumbImage then
          view.mThumbImage.setBounds(view.ThumbX-view.mThumbSize/2,view.ThumbY-view.mThumbSize/2,view.ThumbX+view.mThumbSize/2,view.ThumbY+view.mThumbSize/2)
          view.mThumbImage.draw(canvas)
         else
          paint.setColor(view.mThumbColor)
          paint.setStyle(Paint.Style.FILL)
          canvas.drawCircle(view.ThumbX,view.ThumbY,view.mThumbSize,paint)
        end
      end))
      return view
    end,
    updateSliderState=function(view,touchX,touchY)
      local distanceX=touchX-view.mCircleCenterX
      local distanceY=view.mCircleCenterY-touchY
      view.mAngle=p2w(distanceX, distanceY)
      view.onSliderMoved(view,(view.mAngle-view.mStartAngle)/(2*math.pi)%1)
      view.update()
      return view
    end,
    setPosition=function(view,pos)
      if pos>=0 and pos<=1 then
        view.mAngle=view.mStartAngle+pos*2*math.pi
        view.onSliderMoved(view,pos)
        view.update()
      end
      return view
    end,
  },
}
return DuoCircularSlider