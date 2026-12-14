#import <AVFoundation/AVFoundation.h>
#import <CoreMedia/CoreMedia.h>
#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#include <algorithm>
#include <array>
#include <cmath>
#include <vector>
using namespace std;
constexpr int W = 1600, H = 1000, FPS = 30, NUM = 600;
static void check(bool good, NSString *why) {
    if (!good) {
        NSLog(@"%@", why);
        exit(2);
    }
}
struct Stop {
    int frame;
    int index;
};
static Stop stops[] = {{0, 10},  {21, 10}, {54, 11}, {84, 12},  {128, 13}, {164, 14}, {193, 15},
                       {237, 0}, {268, 1}, {302, 2}, {336, 3},  {367, 4},  {410, 5},  {449, 6},
                       {490, 7}, {523, 8}, {550, 9}, {580, 10}, {601, 10}};

int main(int argc, char **argv) {
    @autoreleasepool {
        check(argc == 2, @"Expected the output MP4 path");
        NSURL *url = [NSURL fileURLWithPath:[NSString stringWithUTF8String:argv[1]]];
        NSError *error = nil;
        AVAssetWriter *movie = [[AVAssetWriter alloc] initWithURL:url
                                                         fileType:AVFileTypeMPEG4
                                                            error:&error];
        check(movie != nil, error.description);
        movie.shouldOptimizeForNetworkUse = YES;
        NSDictionary *props = @{
            AVVideoAverageBitRateKey : @10000000,
            AVVideoMaxKeyFrameIntervalKey : @60,
            AVVideoExpectedSourceFrameRateKey : @(FPS),
            AVVideoProfileLevelKey : AVVideoProfileLevelH264HighAutoLevel
        };
        NSDictionary *spec = @{
            AVVideoCodecKey : AVVideoCodecTypeH264,
            AVVideoWidthKey : @(W),
            AVVideoHeightKey : @(H),
            AVVideoCompressionPropertiesKey : props,
            AVVideoColorPropertiesKey : @{
                AVVideoColorPrimariesKey : AVVideoColorPrimaries_ITU_R_709_2,
                AVVideoTransferFunctionKey : AVVideoTransferFunction_ITU_R_709_2,
                AVVideoYCbCrMatrixKey : AVVideoYCbCrMatrix_ITU_R_709_2
            }
        };
        AVAssetWriterInput *input =
            [AVAssetWriterInput assetWriterInputWithMediaType:AVMediaTypeVideo outputSettings:spec];
        input.expectsMediaDataInRealTime = NO;
        NSDictionary *pa = @{
            (id)kCVPixelBufferPixelFormatTypeKey : @(kCVPixelFormatType_32BGRA),
            (id)kCVPixelBufferWidthKey : @(W),
            (id)kCVPixelBufferHeightKey : @(H),
            (id)kCVPixelBufferIOSurfacePropertiesKey : @{}
        };
        AVAssetWriterInputPixelBufferAdaptor *adapt = [AVAssetWriterInputPixelBufferAdaptor
            assetWriterInputPixelBufferAdaptorWithAssetWriterInput:input
                                       sourcePixelBufferAttributes:pa];
        [movie addInput:input];
        check([movie startWriting], movie.error.description);
        [movie startSessionAtSourceTime:kCMTimeZero];
        vector<vector<unsigned char>> src(16);
        for (int i = 0; i < 16; i++) {
            NSData *d =
                [NSData dataWithContentsOfFile:[NSString stringWithFormat:@"preview/%d.rgba", i]];
            check(d.length == W * H * 4, @"Frame unavailable");
            src[i].resize(W * H * 4);
            auto a = src[i].data();
            auto b = (const unsigned char *)d.bytes;
            for (int j = 0; j < W * H * 4; j += 4) {
                a[j] = b[j + 2];
                a[j + 1] = b[j + 1];
                a[j + 2] = b[j];
                a[j + 3] = 255;
            }
        }
        int s = 0;
        for (int i = 0; i < NUM; i++)
            @autoreleasepool {
                while (stops[s + 1].frame <= i)
                    s++;
                const Stop from = stops[s], to = stops[s + 1];
                float u = (i - from.frame) / float(to.frame - from.frame);
                float ease = (1 - cosf(float(M_PI) * u)) * .5f;
                const int t = lroundf(256 * ease);
                for (int w = 0; !input.readyForMoreMediaData; w++) {
                    check(movie.status == AVAssetWriterStatusWriting && w < 10000,
                          movie.error.description ?: @"Timeout");
                    usleep(1200);
                }
                CVPixelBufferRef pb = nil;
                check(CVPixelBufferPoolCreatePixelBuffer(NULL, adapt.pixelBufferPool, &pb) ==
                          kCVReturnSuccess,
                      @"Couldn't allocate frame");
                CVPixelBufferLockBaseAddress(pb, 0);
                auto rowSize = CVPixelBufferGetBytesPerRow(pb);
                auto dst = (unsigned char *)CVPixelBufferGetBaseAddress(pb);
                for (int y = 0; y < H; y++) {
                    const unsigned char *a = src[from.index].data() + y * W * 4,
                                        *b = src[to.index].data() + y * W * 4;
                    unsigned char *out = dst + rowSize * y;
                    for (int x = 0; x < W * 4; x++) {
                        out[x] = ((256 - t) * a[x] + t * b[x] + 128) >> 8;
                    }
                }
                CVPixelBufferUnlockBaseAddress(pb, 0);
                BOOL ok = [adapt appendPixelBuffer:pb withPresentationTime:CMTimeMake(i, FPS)];
                CVPixelBufferRelease(pb);
                check(ok, movie.error.description);
            }
        [movie endSessionAtSourceTime:CMTimeMake(NUM, FPS)];
        [input markAsFinished];
        auto sem = dispatch_semaphore_create(0);
        [movie finishWritingWithCompletionHandler:^{
          dispatch_semaphore_signal(sem);
        }];
        dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, 30LL * NSEC_PER_SEC));
        check(movie.status == AVAssetWriterStatusCompleted, movie.error.description);

        AVURLAsset *file = [AVURLAsset URLAssetWithURL:url options:nil];
        auto track = [file tracksWithMediaType:AVMediaTypeVideo].firstObject;
        check(track != nil && track.naturalSize.width == W && track.naturalSize.height == H,
              @"Invalid video size");
        check(fabs(CMTimeGetSeconds(file.duration) - 20) < .03, @"Duration mismatch");
        AVAssetReader *reader = [[AVAssetReader alloc] initWithAsset:file error:&error];
        auto port = [AVAssetReaderTrackOutput
            assetReaderTrackOutputWithTrack:track
                             outputSettings:@{
                                 (id)kCVPixelBufferPixelFormatTypeKey : @(kCVPixelFormatType_32BGRA)
                             }];
        [reader addOutput:port];
        check([reader startReading], reader.error.description);
        int f = 0, k = 0;
        while (true)
            @autoreleasepool {
                auto buf = [port copyNextSampleBuffer];
                if (!buf)
                    break;
                if (f == stops[k].frame) {
                    auto img = CMSampleBufferGetImageBuffer(buf);
                    CVPixelBufferLockBaseAddress(img, kCVPixelBufferLock_ReadOnly);
                    auto p = (unsigned char *)CVPixelBufferGetBaseAddress(img);
                    const auto a = src[stops[k].index].data();
                    double err = 0;
                    for (int j = 0; j < H; j++)
                        for (int x = 0; x < W * 4; x += 4)
                            for (int c = 0; c < 3; c++)
                                err += abs(a[j * W * 4 + x + c] -
                                           p[CVPixelBufferGetBytesPerRow(img) * j + x + c]);
                    err /= (3 * W * H);
                    printf("Frame %d | still %d | mean difference %.2f\n", f, stops[k].index, err);
                    check(err < 9, @"Preview verification failed");
                    CVPixelBufferUnlockBaseAddress(img, kCVPixelBufferLock_ReadOnly);
                    k++;
                }
                CFRelease(buf);
                f++;
            }
        check(f == NUM && reader.status == AVAssetReaderStatusCompleted, @"Incomplete movie");
        printf("Verified 20 second loop, 600 frames decoded\n");
    }
}
