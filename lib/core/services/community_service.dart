import 'dart:async';

class CommunityPost {
  final String id;
  final String creatorName;
  final String creatorAvatar;
  final String creatorTitle;
  final String content;
  final String? postImage;
  final int likes;
  final int comments;
  bool isLiked;
  bool isFollowingCreator;
  final String timeAgo;

  CommunityPost({
    required this.id,
    required this.creatorName,
    required this.creatorAvatar,
    required this.creatorTitle,
    required this.content,
    this.postImage,
    required this.likes,
    required this.comments,
    this.isLiked = false,
    this.isFollowingCreator = false,
    required this.timeAgo,
  });
}

class CommunityService {
  final List<CommunityPost> _posts = [];

  CommunityService() {
    _initMockFeed();
  }

  void _initMockFeed() {
    _posts.addAll([
      CommunityPost(
        id: 'post_1',
        creatorName: 'Aria Henderson',
        creatorAvatar: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDolPjIaUtDi2WQ-Q40Xdj8U7WWhqT_xqmJuQ_Ls8FDcrgJcssIqS-i0BBKE3pabSzVfIUcT51oNfpNN1h8v0TR-sV5ETINGv_KRpnBxroFFHFzT70wDrpN0vWGuQFesAAWLrwnNZcYjH5lYg5Obk9oFWhQWI_DO-8kEd02G7jjOp7mnpm7321kCO-LCA7Lueq-HBwmLMznVEs0qIirYl9Lu88DwGSX_EyEweMGhvxHLFuLsV0Bvy_dhAFpHCurzStb75cpJ44zrQIX',
        creatorTitle: 'Pastry Chef & Foodie',
        content: 'Just perfected my sourdough bread recipe! The crust is beautifully crispy and the crumb is so airy. 🥖 It took weeks of tweaking, but active temperature monitoring during bulk fermentation was the game-changer! Feel free to ask about sourdough starters!',
        postImage: 'https://lh3.googleusercontent.com/aida-public/AB6AXuARIbvWUGvMGff8tT_VevsG2OALLhZBUt0rkpwa_MdJrck3_r_t8TyGSLeur9_jTlmlOTMWia404FpsvNNkzQvIBv5FdekmKQiV5RcSi1uyRDlhHzXRsExLHuSrBVWAOrZEDrBblktt7PL7DS6yIlGJtJw8O37uaUHq_de0uku7-SJoQ8iWeGel_j65BiUpnZ-z3Fi5LU4yCcyaep--Rp18XTBGSDyScrDPhDGAiRXXZUhpeincJqyX-toq0go6AXVDJsQEJlngXJfy',
        likes: 142,
        comments: 28,
        isLiked: true,
        isFollowingCreator: false,
        timeAgo: '2 hrs ago',
      ),
      CommunityPost(
        id: 'post_2',
        creatorName: 'Chef Haroon',
        creatorAvatar: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDolPjIaUtDi2WQ-Q40Xdj8U7WWhqT_xqmJuQ_Ls8FDcrgJcssIqS-i0BBKE3pabSzVfIUcT51oNfpNN1h8v0TR-sV5ETINGv_KRpnBxroFFHFzT70wDrpN0vWGuQFesAAWLrwnNZcYjH5lYg5Obk9oFWhQWI_DO-8kEd02G7jjOp7mnpm7321kCO-LCA7Lueq-HBwmLMznVEs0qIirYl9Lu88DwGSX_EyEweMGhvxHLFuLsV0Bvy_dhAFpHCurzStb75cpJ44zrQIX',
        creatorTitle: 'Traditional Spices Expert',
        content: 'My recipe for Dum Chicken Biryani has finally gone live on CookLens! 🍛 Slow-steamed on hot coals for that incredible smoky essence. Tip: Always soak your long grain basmati rice for exactly 30 minutes before boiling to keep them extra fluffy.',
        postImage: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDVKOk6dpvMzorSOvfqBh1xYcvcd_VQ71deCiQjFkee0DM_y_V72KtwPMCiEG_NXaJkCrX0WsCUlvJ0-1WgczfpWIP-wJ05fHvxVNEOfMHWbs4fl5scJf9LDdctgEQGNR0QLJU-sT-PCwuC-8Kc80q4JPOuV0n8iao3UTxwz3JCzNfvJze-iHuJhrZWrkyNtUe1n9vIytM9QRA992XVNkyOj6roL4e_g0yEZIc4ovfJQ8kNuALyWjLkrfvIxbEmkkAwZAcCg-r-TEyt',
        likes: 310,
        comments: 45,
        isLiked: false,
        isFollowingCreator: true,
        timeAgo: '5 hrs ago',
      ),
      CommunityPost(
        id: 'post_3',
        creatorName: 'Liam Chen',
        creatorAvatar: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDolPjIaUtDi2WQ-Q40Xdj8U7WWhqT_xqmJuQ_Ls8FDcrgJcssIqS-i0BBKE3pabSzVfIUcT51oNfpNN1h8v0TR-sV5ETINGv_KRpnBxroFFHFzT70wDrpN0vWGuQFesAAWLrwnNZcYjH5lYg5Obk9oFWhQWI_DO-8kEd02G7jjOp7mnpm7321kCO-LCA7Lueq-HBwmLMznVEs0qIirYl9Lu88DwGSX_EyEweMGhvxHLFuLsV0Bvy_dhAFpHCurzStb75cpJ44zrQIX',
        creatorTitle: 'Modern Healthy Dietitian',
        content: 'Tried the CookLens AI Scanner on a few leftover vegetables. It suggested a Creamy Basil Salad and it was fantastic! Saved me a trip to the supermarket and reduced food waste. Clean cooking is sustainable cooking! 🥬💚',
        postImage: null,
        likes: 78,
        comments: 12,
        isLiked: false,
        isFollowingCreator: false,
        timeAgo: '1 day ago',
      )
    ]);
  }

  Future<List<CommunityPost>> getFeedPosts() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return _posts;
  }

  Future<void> toggleLike(String postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      _posts[index] = CommunityPost(
        id: post.id,
        creatorName: post.creatorName,
        creatorAvatar: post.creatorAvatar,
        creatorTitle: post.creatorTitle,
        content: post.content,
        postImage: post.postImage,
        likes: post.isLiked ? post.likes - 1 : post.likes + 1,
        comments: post.comments,
        isLiked: !post.isLiked,
        isFollowingCreator: post.isFollowingCreator,
        timeAgo: post.timeAgo,
      );
    }
  }

  Future<void> toggleFollowCreator(String postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      _posts[index] = CommunityPost(
        id: post.id,
        creatorName: post.creatorName,
        creatorAvatar: post.creatorAvatar,
        creatorTitle: post.creatorTitle,
        content: post.content,
        postImage: post.postImage,
        likes: post.likes,
        comments: post.comments,
        isLiked: post.isLiked,
        isFollowingCreator: !post.isFollowingCreator,
        timeAgo: post.timeAgo,
      );
    }
  }

  Future<bool> createPost(String content, String? imagePath) async {
    await Future.delayed(const Duration(seconds: 1));
    _posts.insert(
      0,
      CommunityPost(
        id: 'post_${_posts.length + 1}',
        creatorName: 'You (Chef)',
        creatorAvatar: 'https://lh3.googleusercontent.com/aida-public/AB6AXuDolPjIaUtDi2WQ-Q40Xdj8U7WWhqT_xqmJuQ_Ls8FDcrgJcssIqS-i0BBKE3pabSzVfIUcT51oNfpNN1h8v0TR-sV5ETINGv_KRpnBxroFFHFzT70wDrpN0vWGuQFesAAWLrwnNZcYjH5lYg5Obk9oFWhQWI_DO-8kEd02G7jjOp7mnpm7321kCO-LCA7Lueq-HBwmLMznVEs0qIirYl9Lu88DwGSX_EyEweMGhvxHLFuLsV0Bvy_dhAFpHCurzStb75cpJ44zrQIX',
        creatorTitle: 'Passionate Cook',
        content: content,
        postImage: imagePath,
        likes: 0,
        comments: 0,
        isLiked: false,
        isFollowingCreator: false,
        timeAgo: 'Just now',
      ),
    );
    return true;
  }
}
