import 'dart:async';

class StorageService {
  Future<String> uploadImage(String localPath) async {
    await Future.delayed(const Duration(seconds: 2)); // Simulate upload delay
    
    // Return a beautiful default mockup image from CookLens gallery depending on random chance
    return 'https://lh3.googleusercontent.com/aida-public/AB6AXuBRPNCcF847rreunr2NPP3a6qdx2ZPqx8rzyDszgLlJVZt2UUPu19D5FyY10QiGmXJ98q2HfgCn-XG4VuNYpbJSC8z9f2wAf_xEDnS74Eyt-S4bT-R8Rk9o3ejxD12PniYDFxG7nNcpR1sA5I2r8iAI-t5xVlyooEYRtj-mVdHNhbw_g-6q9XgIQsozs3aqL1MaOaUjSA_oVNjsCBVznzjLSzpGnp8KsTlm6hNXhoJfOf5Rcv_reX9j3ibCxMeuzaHAQ63bymEPi-SB';
  }
}
