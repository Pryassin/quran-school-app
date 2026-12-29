import 'package:flutter/material.dart';

/// The picture of every course.
// TODO: Show the photo of the course, as in Figma, once the API has it
const courseImage = AssetImage('assets/images/course.jpg');

/// The picture of every group.
// TODO: Show the photo of the group, as in Figma, once the API has it
const groupImage = AssetImage('assets/images/group.jpg');

/// Round picture of a group. Figma: 40 or 52 px.
class GroupPhoto extends StatelessWidget {
  final double size;

  const GroupPhoto({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) =>
      CircleAvatar(radius: size / 2, backgroundImage: groupImage);
}
