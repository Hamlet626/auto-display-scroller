import 'package:auto_display_scroller/others/resized_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:infinite_listview/infinite_listview.dart';

import '../../../extensions/use_infinite_listview.dart';

class AutoDisplayScroller{
  late void Function()? next;
  late void Function()? pre;
}

class AutoDisplayListView extends HookConsumerWidget {
  final double height;
  final List<String> urls;
  final AutoDisplayScroller? controller;
  final double seperateSpace;
  final Color seperateColor;
  final int? quality;
  const AutoDisplayListView(this.urls, {
    this.controller, this.height=240, this.seperateSpace=0,
    this.seperateColor=Colors.white, this.quality, Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    if(urls.isEmpty)return Center(child: Image.asset("images/default_avatar.jpeg",fit: BoxFit.contain,),);
    final offsets=useRef<List<double>>(List.generate(urls.length, (i) => 120));
    final sc=useInfiniteScrollController(keys: urls);
    final total=useRef<double>(0);
    final refresher=useState(0);
    final isMounted = useIsMounted();
    useEffect((){
      total.value=0;
      offsets.value=List.generate(urls.length, (i) => 120);
      List.generate(urls.length, (i) => Image.network(urls[i]).image
          .resolve(const ImageConfiguration())
          .addListener(
          ImageStreamListener((ImageInfo info, bool _) {
            int w = info.image.width;
            int h = info.image.height;
            offsets.value[i]=height/h*w+seperateSpace;
            total.value+=offsets.value[i];
            if(isMounted()&&total.value==offsets.value.reduce((v, e) => v+e))
              refresher.value++;
          })));
      return null;
    },urls);
    useEffect(() {
      controller?.next=()=>scroll(sc, offsets.value,total.value);
      controller?.pre=()=>scroll(sc, offsets.value,total.value,next: false);
      return null;
    },[controller]);
    useStream(Stream.periodic(const Duration(seconds: 2),(i)=>scroll(sc,offsets.value,total.value)));
    return InfiniteListView.builder(key:Key(urls.join()),controller:sc,scrollDirection: Axis.horizontal,
        itemBuilder: (context,i){
          return Container(width:offsets.value[i%urls.length],padding: EdgeInsets.only(right: seperateSpace),
              color: seperateColor,
              child:ResizedImage(urls[i%urls.length], quality:quality, fit: BoxFit.fitHeight,));});
  }

  scroll(InfiniteScrollController sc,List<double> offsets,double totalL,{bool next=true}){
    if(totalL==0)return;
    double o=0;
    double? m;
    int i=offsets.indexWhere((e){
      m=(sc.offset%totalL)-(o+=e);
      return m!<-28;
    });
    if(i==-1){
      m=(sc.offset%totalL)-(o+=offsets[0]);
    }
    if(!next)m=m!+offsets[i%offsets.length]+offsets[(i-1)%offsets.length];
    sc.animateTo((sc.offset-m!)-27, duration: const Duration(milliseconds: 200), curve: Curves.ease);
  }
}
