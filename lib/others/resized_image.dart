import 'package:cloudinary_sdk/cloudinary_sdk.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class ResizedImage extends HookConsumerWidget {
  final String url;
  final int? quality;
  final BoxFit? fit;
  const ResizedImage(this.url, {
    Key? key, this.quality,this.fit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final img=quality==null?url:CloudinaryImage(url).transform().quality("$quality").generate()!;
    // final url=gc.img!;
    return Image.network(img,fit: fit,
      loadingBuilder: (ctx,c,prog)=>prog==null?c:const Center(
        child: CircularProgressIndicator(strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white60),
        )),
      errorBuilder: (ctx,e,st)=>Image.network(url,fit: BoxFit.cover,),
    );
  }
}

