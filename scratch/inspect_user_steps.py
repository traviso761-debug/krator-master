import sys, json, os

sys.stdout.reconfigure(encoding='utf-8')

app_data = r"C:\Users\travi\.gemini\antigravity"
conv_id = "b9ab1eb0-3105-4308-899e-8fa987f739e3"
log_path = os.path.join(app_data, "brain", conv_id, ".system_generated", "logs", "transcript.jsonl")

# Let's check each matching step to see what kind of step it is and count clips in it
matching_steps = [2762, 2763, 2765, 2766, 2767, 2768, 2771, 2772, 2775, 2776, 2777, 2779, 2785, 2787, 2795, 2797, 2807, 2809, 2811, 2825, 2853, 2879, 2890, 2901, 2922, 2929, 2944, 2963, 3063, 3082, 3117, 3123, 3135, 3181, 3192, 3223, 3233, 3262, 3296, 3304, 3330, 3345, 3376, 3386, 3407, 3419, 3426, 3429, 3607, 3756]

with open(log_path, "r", encoding="utf-8") as f:
    for idx, line in enumerate(f):
        if idx in matching_steps:
            data = json.loads(line)
            stype = data.get('type')
            source = data.get('source')
            content = data.get('content', '')
            if data.get('truncated_fields'):
                trunc = data.get('truncated_fields')
            else:
                trunc = []
            
            # Count occurrences of clip / id in this step or look for json
            print(f"Step {idx}: type={stype}, source={source}, trunc={trunc}, content_len={len(content)}")
            if source == 'USER_EXPLICIT' or stype == 'USER_INPUT':
                print(f"  USER: {content[:300]}")
