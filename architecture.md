# GPT-2 Architecture

Three diagrams showing (1) the full training-data-to-output pipeline, (2) one transformer block, and (3) multi-head attention internals.

Render with: GitHub, VS Code + Mermaid extension, or paste into https://mermaid.live

---

## Diagram 1 — Full Pipeline

```mermaid
flowchart TD
    subgraph TRAIN["Offline Pre-training  (OpenAI, Feb 2019)"]
        WT["WebText Dataset<br/>45M Reddit outbound links<br/>end-of-2017 cutoff<br/>domains.txt lists top 1,000 sources"]
        PT["Pre-training<br/>Next-token prediction on WebText"]
        CK["GPT-2 Checkpoints<br/>124M · 355M · 774M · 1.5B params<br/>download_model.py"]
        WT --> PT --> CK
    end

    subgraph INFER["Inference"]
        IN["Raw Text Prompt<br/>e.g. 'Once upon a time'"]

        subgraph TOK["BPE Tokenizer  encoder.py"]
            B2U["bytes_to_unicode()<br/>maps 256 bytes → unicode chars"]
            BPE2["Encoder.bpe()<br/>apply learned merge rules"]
            ENC["Encoder.encode()<br/>vocab lookup → token IDs<br/>vocab size = 50,257"]
            B2U --> BPE2 --> ENC
        end

        subgraph EMB["Embeddings  model.py:152-157"]
            WTE["Token Embedding  wte<br/>shape: 50257 × 768<br/>tf.gather(wte, X)"]
            WPE["Positional Embedding  wpe<br/>shape: 1024 × 768<br/>tf.gather(wpe, positions)"]
            ESUM["Element-wise Add<br/>h  shape: batch × seq × 768"]
            WTE --> ESUM
            WPE --> ESUM
        end

        BLK["Transformer Block × 12<br/>model.py:block()<br/>see Diagram 2"]

        LNF["Final LayerNorm  ln_f<br/>norm()  model.py:167"]

        LGT["Logits<br/>matmul(h, wteᵀ)<br/>shape: batch × seq × 50257"]

        subgraph SMP["Sampling  sample.py"]
            TMP["÷ temperature<br/>default 1.0  (lower = less random)"]
            TK["top_k_logits()  line 5<br/>keep top-k, mask rest to -1e10"]
            TP["top_p_logits()  line 25<br/>nucleus: cumsum prob until > p"]
            MN["tf.multinomial()<br/>draw 1 token"]
            TMP --> TK --> TP --> MN
        end

        NT["New Token ID"]
        LP{"Generated<br/>enough tokens?"}
        DEC["Encoder.decode()  encoder.py:103<br/>token IDs → unicode → UTF-8 text"]
        OUT["Output Text"]

        IN --> TOK --> EMB --> BLK --> LNF --> LGT --> SMP --> NT --> LP
        LP -- "No: append & loop" --> BLK
        LP -- "Yes" --> DEC --> OUT
    end

    CK -. "weights loaded at startup" .-> EMB
```

---

## Diagram 2 — Transformer Block  `model.py:block()`

One of 12 identical stacked blocks. Each receives the output of the previous block (or the initial embeddings for block 0) and a KV cache slice for fast autoregressive generation.

```mermaid
flowchart TD
    INB["Input  h<br/>batch × seq × 768"]

    LN1["LayerNorm  ln_1<br/>norm()  model.py:28<br/>learned scale g + bias b"]

    MHA["Multi-Head Self-Attention<br/>attn()  model.py:69<br/>12 heads × 64 features = 768 total<br/>see Diagram 3"]

    R1(["Residual Add<br/>h = h + attn_out"])

    LN2["LayerNorm  ln_2<br/>norm()  model.py:28"]

    MLP["MLP Feed-Forward<br/>mlp()  model.py:115<br/>conv1d 768→3072  +  GELU  +  conv1d 3072→768"]

    R2(["Residual Add<br/>h = h + mlp_out"])

    OUTB["Output  h<br/>batch × seq × 768<br/>+ present KV cache slice"]

    INB --> LN1 --> MHA --> R1 --> LN2 --> MLP --> R2 --> OUTB
    INB -- "skip connection" --> R1
    R1  -- "skip connection" --> R2
```

---

## Diagram 3 — Multi-Head Self-Attention  `model.py:attn()`

```mermaid
flowchart TD
    INX["Input  x<br/>batch × seq × 768"]

    QKV["conv1d  c_attn<br/>model.py:78<br/>768 → 2304  then split into Q, K, V<br/>each: batch × seq × 768"]

    SH["split_heads() + split_states()<br/>reshape to batch × 12 heads × seq × 64"]

    PAST["Concat past K, V<br/>(KV cache from previous tokens)<br/>enables O(1) per-step cost"]

    SD["Scaled Dot-Product<br/>scores = Q · Kᵀ ÷ √64<br/>shape: batch × 12 × seq_q × seq_k"]

    MASK["attention_mask()  model.py:58<br/>causal lower-triangle mask<br/>future positions → -1e10"]

    SOFT["softmax(scores)<br/>attention weights<br/>each row sums to 1"]

    WV["Weighted Sum  weights · V<br/>shape: batch × 12 × seq × 64"]

    MRG["merge_heads() + merge_states()<br/>batch × seq × 768"]

    PROJ["conv1d  c_proj<br/>model.py:104<br/>768 → 768  (output projection)"]

    OUTX["Output<br/>batch × seq × 768<br/>+ present = stack of K,V for caching"]

    INX --> QKV --> SH --> PAST --> SD --> MASK --> SOFT --> WV --> MRG --> PROJ --> OUTX
```

---

## Key Numbers at a Glance

| Hyperparameter | Value | Source |
|---|---|---|
| Vocabulary size | 50,257 tokens | `encoder.json` |
| Context length | 1,024 tokens | `model.py:9` |
| Embedding dim | 768 | `model.py:10` |
| Attention heads | 12 | `model.py:11` |
| Transformer layers | 12 | `model.py:12` |
| MLP hidden dim | 3,072 (768 × 4) | `model.py:116` |
| KV cache shape | `[batch, 12 layers, 2, 12 heads, seq, 64]` | `model.py:132` |
| Training data | WebText (45M Reddit links) | `model_card.md` |
| Training cutoff | End of 2017 | `model_card.md` |
