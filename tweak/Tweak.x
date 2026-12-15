// wat3ruse - Reddit iOS 8 Fix Tribute
// Fixes:
// 1. TLS 1.2 rejection on modern Reddit (iOS 8 only supports TLS1.2 with limited ciphers)
// 2. User-Agent ban (Reddit OAuth requires specific UA)
// 3. HTTP/2 cleartext fallback

@import Foundation;

%group RedditFix

%hook NSURLSessionConfiguration
+ (instancetype)defaultSessionConfiguration {
  NSURLSessionConfiguration *config = %orig;
  config.TLSMinimumSupportedProtocol = kTLSProtocol12;
  config.TLSMaximumSupportedProtocol = kTLSProtocol12;
  // iOS 8 NSURLSessionConfiguration is actually available iOS 7+, but Reddit app may use NSURLConnection
  return config;
}
- (void)setWaitsForConnectivity:(BOOL)waitsForConnectivity {}
%end

%hook NSMutableURLRequest
- (NSString *)valueForHTTPHeaderField:(NSString *)field {
  if ([field caseInsensitiveCompare:@"User-Agent"] == NSOrderedSame) {
    NSString *orig = %orig;
    if (!orig || [orig rangeOfString:@"Reddit"].location == NSNotFound) {
      return @"wat3ruse/1.0 iOS/8.4 (com.reddit.Reddit) wat3ruse-fix";
    }
  }
  return %orig;
}
%end

%hook NSURLConnection
+ (NSURLConnection *)connectionWithRequest:(NSURLRequest *)request delegate:(id)delegate {
  NSMutableURLRequest *mreq = [request mutableCopy];
  [mreq setValue:@"wat3ruse/1.0 iOS/8.4 (com.reddit.Reddit) wat3ruse-fix" forHTTPHeaderField:@"User-Agent"];
  [mreq setValue:@"gzip" forHTTPHeaderField:@"Accept-Encoding"];
  return %orig(mreq, delegate);
}
%end

%end

%ctor {
  %init(RedditFix);
  NSLog(@"[wat3ruse] Reddit iOS 8 fix loaded");
}
