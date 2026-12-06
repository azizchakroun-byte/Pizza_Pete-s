import 'package:flutter/material.dart';
import '../pizza_pete_theme.dart';
import 'dart:typed_data';
import '../utils/app_locale.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key,required this.loading,required this.saving,required this.error,required this.formKey,required this.fullNameCtrl,required this.emailCtrl,required this.phoneCtrl,required this.addressCtrl,required this.avatarBytes,required this.onPickPhoto,required this.onSave});
  final bool loading,saving;
  final String? error;
  final GlobalKey<FormState> formKey;
  final TextEditingController fullNameCtrl,emailCtrl,phoneCtrl,addressCtrl;
  final Uint8List? avatarBytes;
  final VoidCallback onPickPhoto,onSave;
  @override
  Widget build(BuildContext context) {
    if(loading)return const Center(child:CircularProgressIndicator());
    return SingleChildScrollView(padding:const EdgeInsets.all(20),child:Form(key:formKey,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Center(child:Column(children:[Stack(children:[CircleAvatar(radius:54,backgroundColor:PizzaPeteTheme.surfaceLight,backgroundImage:avatarBytes==null?null:MemoryImage(avatarBytes!),child:avatarBytes==null?Icon(Icons.person,size:58,color:PizzaPeteTheme.basil):null),Positioned(right:0,bottom:0,child:IconButton.filled(onPressed:onPickPhoto,icon:const Icon(Icons.camera_alt),tooltip:PizzaPeteLocale.text('Choose profile photo')))]),const SizedBox(height:8),TextButton.icon(onPressed:onPickPhoto,icon:const Icon(Icons.photo_library_outlined),label:Text(PizzaPeteLocale.text('Change profile photo')))])),
      if(error!=null)Padding(padding:const EdgeInsets.only(bottom:12),child:Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error))),
      TextFormField(controller:fullNameCtrl,decoration:InputDecoration(labelText:PizzaPeteLocale.text('Full name'),prefixIcon:const Icon(Icons.person_outline)),validator:(v)=>(v==null||v.trim().isEmpty)?PizzaPeteLocale.text('Enter your name'):null),const SizedBox(height:12),
      TextFormField(controller:emailCtrl,keyboardType:TextInputType.emailAddress,decoration:InputDecoration(labelText:PizzaPeteLocale.text('Email'),prefixIcon:const Icon(Icons.email_outlined)),validator:(v)=>(v==null||!v.contains('@'))?PizzaPeteLocale.text('Enter a valid email'):null),const SizedBox(height:12),
      TextFormField(controller:phoneCtrl,keyboardType:TextInputType.phone,decoration:InputDecoration(labelText:PizzaPeteLocale.text('Phone'),prefixIcon:const Icon(Icons.phone_outlined))),const SizedBox(height:12),
      TextFormField(controller:addressCtrl,maxLines:2,decoration:InputDecoration(labelText:PizzaPeteLocale.text('Delivery address'),prefixIcon:const Icon(Icons.location_on_outlined))),const SizedBox(height:20),
      FilledButton.icon(onPressed:saving?null:onSave,icon:saving?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.save_outlined),label:Text(saving?'Saving…':PizzaPeteLocale.text('Save profile')))
    ])));
  }
}


