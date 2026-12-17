# Feature ideas

## Auto rough cut from all raw videos

User drops in all their videos — multiple files, repeated takes, multiple shots — and hits **Apply**. Rough Cut then:

1. Places every video on the timeline.
2. Chops away the rest automatically: keeps the best take of each repeated line and removes dead air, false starts, and flubbed shots.
3. Clarifies the voice using [ClearerVoice-Studio](https://github.com/modelscope/ClearerVoice-Studio) (speech enhancement/denoising, separation, target speaker extraction, speech super-resolution).
4. Lets the user export the finished cut.

ClearerVoice-Studio is an Apache-2.0 AI speech processing toolkit with pretrained models, `pip install clearvoice`, and NumPy-array inference.
