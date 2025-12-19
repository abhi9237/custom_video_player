import 'dart:developer';
import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:oceaniek/ui/theme/app_colors.dart';

import '../../../../../models/responses/season.dart';

class NextEpisodesWidget extends StatelessWidget {
  final ScrollController? controller;
  final List<Season> seasonList;
  final Function(Episode, int)? onTapEpisode;
  final int selectedIndex;
  const NextEpisodesWidget(
      {super.key,
      required this.selectedIndex,
      this.controller,
      required this.seasonList,
      this.onTapEpisode});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (seasonList.first.episodes != null)
          Text(
            'Next Episodes',
            maxLines: 2,
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        SizedBox(
          height: 5,
        ),
        seasonList.first.episodes != null
            ? Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 0),
                  itemCount: seasonList.first.episodes?.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        log('media_Id${seasonList.first.episodes?[index].media}');
                        onTapEpisode != null
                            ? onTapEpisode!(
                                seasonList.first.episodes?[index] ?? Episode(),
                                index)
                            : null;
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _episodeCard(
                            index,
                            seasonList.first.episodes?[index] ?? Episode(),
                            selectedIndex),
                      ),
                    );
                  },
                ),
              )
            : Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(vertical: 40),
                  alignment: Alignment.center,
                  height: 70,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: AppColor.buttonGrey.withValues(alpha: 0.9)),
                  child: Center(
                    child: Text(
                      'No Episode Found',
                      maxLines: 2,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
      ],
    );
  }
}

Widget _episodeCard(int index, Episode episode, int selectedIndex) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(2),
    child: Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
              color: index == selectedIndex
                  ? AppColor.textGreen
                  : Colors.transparent,
              width: 3)),
      child: Stack(
        children: [
          Image.network(episode.thumbnail ?? ''),

          // Blur overlay like screenshot
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 0.0, sigmaY: 0.0),
              child: Container(
                color: Colors.black.withOpacity(0.1),
              ),
            ),
          ),

          // Text Overlay
          Positioned(
            left: 5,
            bottom: 5,
            right: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  episode.title ?? '',
                  maxLines: 2,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (episode.media == null)
            Positioned(
                top: 5,
                left: 5,
                child: SvgPicture.asset(
                  'assets/icons/svg/premium_new.svg',
                  height: 10,
                  width: 10,
                  fit: BoxFit.contain,
                )),
        ],
      ),
    ),
  );
}
