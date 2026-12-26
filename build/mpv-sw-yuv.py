# mpv's software renderer, made to accept yuv420p too: the film goes to the GPU as it is, and the GPU makes the colours.
# The planes follow each other as in SDL's IYUV: Y, then U and V at half the stride.
import sys
p = sys.argv[1]; s = open(p).read()
def sub(a, b):
    global s
    assert s.count(a) == 1, a
    s = s.replace(a, b)
sub('''        if (!(desc.flags & MP_IMGFLAG_COLOR_RGB) ||''', '''        bool yuv = p->dst_params.imgfmt == IMGFMT_420P;
        if (yuv && ((sz[0] | sz[1]) & 1))
            return MPV_ERROR_INVALID_PARAMETER;
        if (!yuv && (!(desc.flags & MP_IMGFLAG_COLOR_RGB) ||''')
sub('''            desc.num_planes != 1)''', '''            desc.num_planes != 1))''')
sub('''        mp_image_params_guess_csp(&p->dst_params);
''', '''        if (yuv) {
            p->dst_params.repr = p->src_params.repr;
            p->dst_params.color = p->src_params.color;
            p->dst_params.chroma_location = p->src_params.chroma_location;
        }
        mp_image_params_guess_csp(&p->dst_params);
''')
sub('''    wrap_img.stride[0] = *stride;
''', '''    wrap_img.stride[0] = *stride;
    if (wrap_img.num_planes == 3) {
        if (*stride & 1)
            return MPV_ERROR_INVALID_PARAMETER;
        wrap_img.stride[1] = wrap_img.stride[2] = *stride / 2;
        wrap_img.planes[1] = wrap_img.planes[0] + *stride * wrap_img.h;
        wrap_img.planes[2] = wrap_img.planes[1] + *stride / 2 * (wrap_img.h / 2);
    }
''')
# the picture's place on even pixels: a chroma sample covers two by two
sub('''        mp_image_clear_rc_inv(&wrap_img, p->dst_rc);
''', '''        struct mp_rect dst_rc = p->dst_rc;
        if (wrap_img.num_planes == 3) {
            dst_rc.x0 &= ~1; dst_rc.y0 &= ~1; dst_rc.x1 &= ~1; dst_rc.y1 &= ~1;
        }
        mp_image_clear_rc_inv(&wrap_img, dst_rc);
''')
sub('mp_image_crop_rc(&dst, p->dst_rc);', 'mp_image_crop_rc(&dst, dst_rc);')
# same format and size: a copy, not a trip through the scaler
sub('''        if (mp_sws_scale(p->sws, &dst, &src) < 0) {''', '''        if (dst.num_planes == 3 && src.imgfmt == dst.imgfmt && src.w == dst.w && src.h == dst.h) {
            mp_image_copy(&dst, &src);
        } else if (mp_sws_scale(p->sws, &dst, &src) < 0) {''')
open(p, 'w').write(s)
