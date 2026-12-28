// Prints reel/offsets.blood: where FFmpeg keeps the few things Kuro reads, for the headers in vendor/.
#include <stddef.h>
#include <stdio.h>
#include <libavformat/avformat.h>
#include <libavcodec/avcodec.h>
#include <libavutil/pixdesc.h>
#include <libavutil/dict.h>
#include <libavutil/display.h>
#define AT(name, type, field) printf("const %s: u64 = %zu\n", name, offsetof(type, field))
#define IS(name, v) printf("const %s: i32 = %lld\n", name, (long long)(v))
int main(void) {
  puts("/// Written by scripts/ffmpeg.sh from FFmpeg's own headers. Do not change it by hand.\nnamespace reel\n");
  printf("const FF_MAJOR: u32 = %d\n", LIBAVCODEC_VERSION_MAJOR);
  printf("const FF_MINOR: u32 = %d\n", LIBAVCODEC_VERSION_MINOR);
  AT("FMT_NB_STREAMS", AVFormatContext, nb_streams); AT("FMT_STREAMS", AVFormatContext, streams);
  AT("FMT_DURATION", AVFormatContext, duration); AT("FMT_START", AVFormatContext, start_time);
  AT("FMT_RATE", AVFormatContext, bit_rate); AT("FMT_INPUT", AVFormatContext, iformat);
  AT("FMT_NB_CHAPTERS", AVFormatContext, nb_chapters); AT("FMT_CHAPTERS", AVFormatContext, chapters);
  AT("FMT_META", AVFormatContext, metadata); AT("INPUT_NAME", AVInputFormat, name);
  AT("CHAP_BASE", AVChapter, time_base); AT("CHAP_START", AVChapter, start); AT("CHAP_META", AVChapter, metadata);
  AT("ST_PAR", AVStream, codecpar); AT("ST_BASE", AVStream, time_base); AT("ST_START", AVStream, start_time);
  AT("ST_DURATION", AVStream, duration); AT("ST_FPS", AVStream, avg_frame_rate); AT("ST_DISPOSITION", AVStream, disposition);
  AT("ST_META", AVStream, metadata); AT("ST_DISCARD", AVStream, discard);
  AT("PAR_TYPE", AVCodecParameters, codec_type); AT("PAR_ID", AVCodecParameters, codec_id); AT("PAR_FORMAT", AVCodecParameters, format);
  AT("PAR_W", AVCodecParameters, width); AT("PAR_H", AVCodecParameters, height); AT("PAR_RATE", AVCodecParameters, sample_rate);
  AT("PAR_LAYOUT", AVCodecParameters, ch_layout); AT("LAYOUT_N", AVChannelLayout, nb_channels); AT("PAR_TRC", AVCodecParameters, color_trc); AT("PAR_PRIM", AVCodecParameters, color_primaries); AT("PAR_SPACE", AVCodecParameters, color_space); AT("PAR_SAR", AVCodecParameters, sample_aspect_ratio);
  AT("PAR_BITS", AVCodecParameters, bit_rate); AT("PAR_SIDE", AVCodecParameters, coded_side_data); AT("PAR_NB_SIDE", AVCodecParameters, nb_coded_side_data);
  AT("SIDE_DATA", AVPacketSideData, data); AT("SIDE_TYPE", AVPacketSideData, type); printf("const SIDE_SIZE: u64 = %zu\n", sizeof(AVPacketSideData));
  AT("CTX_HW", AVCodecContext, hw_device_ctx); AT("CTX_THREADS", AVCodecContext, thread_count); AT("CTX_SKIP", AVCodecContext, skip_frame);
  AT("CTX_BASE", AVCodecContext, pkt_timebase); AT("CTX_LOOP", AVCodecContext, skip_loop_filter);
  AT("PKT_STREAM", AVPacket, stream_index); AT("PKT_PTS", AVPacket, pts); AT("PKT_DTS", AVPacket, dts); AT("PKT_SIZE", AVPacket, size); AT("PKT_FLAGS", AVPacket, flags);
  AT("FR_DATA", AVFrame, data); AT("FR_EXT", AVFrame, extended_data); AT("FR_LINE", AVFrame, linesize); AT("FR_W", AVFrame, width); AT("FR_H", AVFrame, height); AT("FR_FORMAT", AVFrame, format);
  AT("FR_PTS", AVFrame, best_effort_timestamp); AT("FR_DUR", AVFrame, duration); AT("FR_N", AVFrame, nb_samples); AT("FR_RATE", AVFrame, sample_rate);
  AT("FR_LAYOUT", AVFrame, ch_layout); AT("FR_SAR", AVFrame, sample_aspect_ratio); AT("FR_RANGE", AVFrame, color_range); AT("FR_TRC", AVFrame, color_trc);
  AT("FR_SPACE", AVFrame, colorspace); AT("FR_PRIM", AVFrame, color_primaries);
  AT("DICT_VALUE", AVDictionaryEntry, value);
  AT("DESC_FLAGS", AVPixFmtDescriptor, flags); AT("DESC_DEPTH", AVPixFmtDescriptor, comp[0].depth); AT("DESC_NAME", AVPixFmtDescriptor, name);
  IS("PIX_VT", AV_PIX_FMT_VIDEOTOOLBOX); IS("PIX_NV12", AV_PIX_FMT_NV12); IS("PIX_P010", AV_PIX_FMT_P010LE); IS("PIX_BGRA", AV_PIX_FMT_BGRA); IS("PIX_RGBA", AV_PIX_FMT_RGBA);
  IS("FLAG_RGB", AV_PIX_FMT_FLAG_RGB); IS("SAMPLE_FLT", AV_SAMPLE_FMT_FLT); IS("SIDE_MATRIX", AV_PKT_DATA_DISPLAYMATRIX);
  IS("DISP_ATTACHED", AV_DISPOSITION_ATTACHED_PIC); IS("DISP_DEFAULT", AV_DISPOSITION_DEFAULT); IS("SKIP_NONKEY", AVDISCARD_NONKEY); IS("SKIP_ALL", AVDISCARD_ALL); IS("SKIP_DEFAULT", AVDISCARD_DEFAULT);
  IS("TRC_PQ", AVCOL_TRC_SMPTE2084); IS("TRC_HLG", AVCOL_TRC_ARIB_STD_B67); IS("ERR_AGAIN", AVERROR(EAGAIN)); IS("ERR_EOF", AVERROR_EOF);
  IS("CODEC_AV1", AV_CODEC_ID_AV1); IS("HW_VT", AV_HWDEVICE_TYPE_VIDEOTOOLBOX); IS("SEEK_BACK", AVSEEK_FLAG_BACKWARD); IS("RANGE_FULL", AVCOL_RANGE_JPEG); IS("SPACE_NONE", AVCOL_SPC_UNSPECIFIED);
  printf("const NO_PTS: i64 = -9223372036854775807 - 1\n");
  return 0;
}
