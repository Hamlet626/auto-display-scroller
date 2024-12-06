import 'package:auto_display_scroller/others/popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:url_launcher/url_launcher.dart';

typedef ImageErrorWidgetBuilder = Widget Function(
    BuildContext context,
    Object error,
    StackTrace? stackTrace,
    double size,
    Function() ontap
    );

class ImagesPopup extends HookWidget {
  final String? title;
  final List<String> urls;
  final int initial;
  ///0 smaill, 1 median ,2 large
  final int scrSize;
  final ImageErrorWidgetBuilder? errorBuilder;
  const ImagesPopup({Key? key,this.title="Images",required this.urls,this.initial=0,this.scrSize=0,this.errorBuilder}) : super(key: key);

  static show(BuildContext context,List<String> data,String? title,int? initial,{int scrSize=0,ImageErrorWidgetBuilder? errorBuilder}){
    final double spc = scrSize==0?24:scrSize==1?32:64;
    Navigator.of(context,rootNavigator: true).push(PopupLayout(
        opacity: 0.9 ,bgColor: Colors.black.withOpacity(0.8),
        top: 32,bottom: 32, left: spc, right: spc,
        child: ImagesPopup(urls: data,title: title,initial: initial??0,
          scrSize: scrSize,errorBuilder: errorBuilder,)));
  }

  @override
  Widget build(BuildContext context) {
    final i=useState(initial);
    final double maxh = scrSize==0?240:scrSize==1?640:800;
    final double belowSize = scrSize==0?64:scrSize==1?96:120;
    final tt=Theme.of(context).textTheme;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children: [
      if(title!=null)Text(title!,style: (scrSize==0?tt.titleMedium:tt.titleLarge)?.copyWith(color: Colors.white),),
      const SizedBox(height: 32,),
      Expanded(child: Center(
        child: ConstrainedBox(constraints:BoxConstraints(maxHeight: maxh),
            child: _buildImage(i)),)),
      const SizedBox(height: 32,),
      _buildList(i,belowSize)
    ],);
  }

  Widget _buildImage(ValueNotifier<int> i)=>
      Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,crossAxisAlignment:CrossAxisAlignment.stretch,children: [
        i.value==0?SizedBox(width: 24,):
        InkWell(child: Icon(Icons.chevron_left,color: Colors.white,),
          onTap: ()=>i.value=i.value-1,),
        GestureDetector(child:r16Cut(Image.network(urls[i.value],fit: BoxFit.fitHeight,
            errorBuilder: errorBuilder==null?null:(ctx,err,st)=>errorBuilder!(ctx,err,st,80,
                    ()=>launchUrl(Uri.parse(urls[i.value]),webOnlyWindowName: urls[i.value]))
        )),
          onTap: ()=>launchUrl(Uri.parse(urls[i.value]),webOnlyWindowName: urls[i.value]),
        ),
        i.value==urls.length-1?SizedBox(width: 24,):
        InkWell(child: Icon(Icons.chevron_right,color: Colors.white,),
          onTap: ()=>i.value=i.value+1,)
      ],);

  Widget _buildList(ValueNotifier<int> i,double size)=>
      SingleChildScrollView(scrollDirection:Axis.horizontal,child: Row(
        children: urls.map((e) => GestureDetector(
          child:r16Cut(Image.network(e,width: size,height: size,fit: BoxFit.contain,
              errorBuilder: errorBuilder==null?null:(ctx,err,st)=>errorBuilder!(ctx,err,st,size,()=>i.value=urls.indexOf(e)))),
          onTap: ()=>i.value=urls.indexOf(e),
        )).toList().expand((e) => [e,const SizedBox(width: 32,)]).toList()..removeLast(),),);

}

class r16Cut extends HookWidget {
  final Widget child;
  const r16Cut(this.child, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(clipBehavior: Clip.hardEdge,
        decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(16))),
        child:child);
  }
}