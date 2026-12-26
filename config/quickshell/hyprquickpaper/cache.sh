#!/usr/bin/env bash

CONFIG="$1/config.json"

wallpaper_path=$(jq -r '.wallpaper_path' "$CONFIG")
cache_path=$(jq -r '.cache_path' "$CONFIG")
cache_batch_size=$(jq -r '.cache_batch_size' "$CONFIG")

mkdir -p "$cache_path"

echo "Wallpaper path: $wallpaper_path"
echo "Cache path: $cache_path"

# Process all files in wallpaper directory
find "$wallpaper_path" -type f | while read -r file; do
    filename=$(basename "$file")
    out="$cache_path/$filename"
    
    # Skip if thumbnail already exists
    if [[ -f "$out" ]]; then
        continue
    fi
    
    echo "Generating thumbnail for $filename"
    
    # Check if it's a preset file
    if [[ "$filename" == *.preset ]]; then
        # Get the TOML file path from the preset file
        toml_path=$(cat "$file")
        # Check if the preset content points to an image file directly
        if [[ "$toml_path" == *.jpeg || "$toml_path" == *.jpg || "$toml_path" == *.png || "$toml_path" == *.gif ]]; then
            # Preset points to image file directly - create thumbnail of the image
            if [[ -f "$toml_path" ]]; then
                # Create thumbnail of image
                magick "$toml_path" -thumbnail x500 -strip -quality 85 "png:$out" &
                echo "Using image file from preset: $(basename "$toml_path")"
                continue  # Skip the TOML processing below
            else
                echo "Warning: Image file from preset not found: $toml_path"
                # Fall through to TOML processing (will fail and go to fallback)
            fi
        fi
        
        # Check if the TOML file exists
        if [[ -f "$toml_path" ]]; then
            # Extract all layers from the TOML
            # Find all line numbers that start with [[global.layers]]
            layer_lines=$(grep -n "^\[\[global.layers\]\]" "$toml_path" | cut -d: -f1)
            
            if [[ -n "$layer_lines" ]]; then
                # Convert to array
                IFS=$'\n' read -d '' -r -a layer_line_nums <<<"$layer_lines"
                # Get total number of lines in file
                total_lines=$(wc -l < "$toml_path")
                
                # Process each layer (we have N layers, so N-1 intervals between starts, plus last layer to EOF)
                num_layers=${#layer_line_nums[@]}
                layer_images=()
                
                for i in "${!layer_line_nums[@]}"; do
                    start_line=${layer_line_nums[$i]}
                    # Determine end line: next layer start, or end of file for last layer
                    if [[ $i -lt $((num_layers-1)) ]]; then
                        end_line=${layer_line_nums[$((i+1))]}
                    else
                        end_line=$total_lines
                    fi
                    
                    # Extract this layer's section
                    layer_section=$(sed -n "${start_line},${end_line}p" "$toml_path")
                    
                    # Extract properties using robust sed
                    layer_path=$(echo "$layer_section" | grep 'path =' | sed 's/^.*path = //' | sed 's/[" ]*//g' | sed 's/#.*$//')
                    layer_scale_raw=$(echo "$layer_section" | grep 'scale =' | sed 's/.*scale = //' | sed 's/[^0-9.]//g')
                    layer_opacity_raw=$(echo "$layer_section" | grep 'opacity =' | sed 's/.*opacity = //' | sed 's/[^0-9.]//g')
                    
                    # Default values
                    layer_scale=${layer_scale_raw:-1.0}
                    layer_opacity=${layer_opacity_raw:-1.0}
                    
                    # Validate layer path
                    if [[ -n "$layer_path" && -f "$layer_path" ]]; then
                        # Process this layer
                        rand_val=$RANDOM
                        layer_scaled="/tmp/layer_scaled_${rand_val}.png"
                        layer_opacity_img="/tmp/layer_opacity_${rand_val}.png"
                        
                        # Calculate resize percentage properly (scale * 100) using awk
                        resize_percent=$(echo "$layer_scale" | awk '{print $1 * 100}')
                        magick "$layer_path" -resize "${resize_percent}%" "$layer_scaled" 2>/dev/null
                        if [[ -f "$layer_scaled" ]]; then
                            magick "$layer_scaled" -alpha set -channel A -evaluate multiply ${layer_opacity} +channel "$layer_opacity_img" 2>/dev/null
                            if [[ -f "$layer_opacity_img" ]]; then
                                layer_images+=("$layer_opacity_img")
                            fi
                        fi
                        rm -f "$layer_scaled" 2>/dev/null
                    else
                        echo "Warning: Layer path invalid or file not found: $layer_path"
                    fi
                done
                
                # If we have layers to composite
                if [[ ${#layer_images[@]} -gt 0 ]]; then
                    # Create composite by layering back to front
                    if [[ ${#layer_images[@]} -eq 1 ]]; then
                        # Only one layer, just use it
                        cp "${layer_images[0]}" "/tmp/composited.png"
                    else
                        # Multiple layers - composite them
                        # Start with transparent canvas sized to fit all layers
                        # We'll use the first layer as base size reference
                        magick "${layer_images[0]}" -format "%w %h" info:/tmp/base_size.txt 2>/dev/null
                        read base_w base_h < /tmp/base_size.txt 2>/dev/null
                        
                        if [[ -n "$base_w" && -n "$base_h" ]]; then
                            # Create transparent canvas
                            magick -size "${base_w}x${base_h}" xc:none "/tmp/composite_base.png"
                            
                            # Composite each layer in order
                            composite_cmd="magick /tmp/composite_base.png"
                            for layer_img in "${layer_images[@]}"; do
                                composite_cmd+=" $layer_img -composite"
                            done
                            composite_cmd+=" /tmp/composited.png"
                            
                            # Execute composite command and check for errors
                            if ! eval "$composite_cmd"; then
                                echo "ERROR: Composite command failed: $composite_cmd" >&2
                                # Fallback to single layer if composite fails
                                cp "${layer_images[0]}" "/tmp/composited.png"
                            fi
                        else
                            # Fallback if we can't get size
                            cp "${layer_images[0]}" "/tmp/composited.png"
                        fi
                    fi
                    
                    # Create thumbnail of composite in background
                    magick "/tmp/composited.png" -thumbnail x500 -strip -quality 85 "png:$out" &
                    thumbnail_pid=$!
                    echo "Using multi-layer composite from preset: ${#layer_images[@]} layers"
                    
                    # Wait for thumbnail command to complete
                    wait $thumbnail_pid
                    
                    # Clean up temporary files
                    rm -f /tmp/layer_opacity_*.png /tmp/composited.png /tmp/composite_base.png /tmp/base_size.txt 2>/dev/null
                else
                    # No valid layers found, fallback
                    preset_name="${filename%.preset}"
                    magick -size 500x500 xc:#4a90e2 -gravity center -fill white -pointsize 36 -annotate +0+0 "$preset_name" -strip -quality 85 "png:$out" &
                    echo "Fallback: No valid layers, creating preset thumbnail for $preset_name"
                fi
            else
                # No layers found, fallback
                preset_name="${filename%.preset}"
                magick -size 500x500 xc:#4a90e2 -gravity center -fill white -pointsize 36 -annotate +0+0 "$preset_name" -strip -quality 85 "png:$out" &
                echo "Fallback: No layers found, creating preset thumbnail for $preset_name"
            fi
        elif [[ "$toml_path" == *"[[global.layers]]"* ]]; then
            # Process direct TOML content
            preset_name="${filename%.preset}"
            echo "Processing direct TOML content in preset: $preset_name"
            
            # Extract all layers from the TOML content
            # Find all line numbers that start with [[global.layers]]
            layer_lines=$(echo "$toml_path" | grep -n "^\[\[global.layers\]\]" | cut -d: -f1)
            
            if [[ -n "$layer_lines" ]]; then
                # Convert to array
                IFS=$'\n' read -d '' -r -a layer_line_nums <<<"$layer_lines"
                # Get total number of lines in content
                total_lines=$(echo "$toml_path" | wc -l)
                
                # Process each layer (we have N layers, so N-1 intervals between starts, plus last layer to EOF)
                num_layers=${#layer_line_nums[@]}
                layer_images=()
                
                for i in "${!layer_line_nums[@]}"; do
                    start_line=${layer_line_nums[$i]}
                    # Determine end line: next layer start, or end of file for last layer
                    if [[ $i -lt $((num_layers-1)) ]]; then
                        end_line=${layer_line_nums[$((i+1))]}
                    else
                        end_line=$total_lines
                    fi
                    
                    # Extract this layer's section
                    layer_section=$(echo "$toml_path" | sed -n "${start_line},${end_line}p")
                    
                    # Extract properties using robust sed
                    layer_path=$(echo "$layer_section" | grep 'path =' | sed 's/^.*path = //' | sed 's/[" ]*//g' | sed 's/#.*$//')
                    layer_scale_raw=$(echo "$layer_section" | grep 'scale =' | sed 's/.*scale = //' | sed 's/[^0-9.]//g')
                    layer_opacity_raw=$(echo "$layer_section" | grep 'opacity =' | sed 's/.*opacity = //' | sed 's/[^0-9.]//g')
                    
                    # Default values
                    layer_scale=${layer_scale_raw:-1.0}
                    layer_opacity=${layer_opacity_raw:-1.0}
                    
                    # Validate layer path
                    if [[ -n "$layer_path" && -f "$layer_path" ]]; then
                        # Process this layer
                        rand_val=$RANDOM
                        layer_scaled="/tmp/layer_scaled_${rand_val}.png"
                        layer_opacity_img="/tmp/layer_opacity_${rand_val}.png"
                        
                        # Calculate resize percentage properly (scale * 100) using awk
                        resize_percent=$(echo "$layer_scale" | awk '{print $1 * 100}')
                        magick "$layer_path" -resize "${resize_percent}%" "$layer_scaled" 2>/dev/null
                        if [[ -f "$layer_scaled" ]]; then
                            magick "$layer_scaled" -alpha set -channel A -evaluate multiply ${layer_opacity} +channel "$layer_opacity_img" 2>/dev/null
                            if [[ -f "$layer_opacity_img" ]]; then
                                layer_images+=("$layer_opacity_img")
                            fi
                        fi
                        rm -f "$layer_scaled" 2>/dev/null
                    else
                        echo "Warning: Layer path invalid or file not found: $layer_path"
                    fi
                done
                
                # If we have layers to composite
                if [[ ${#layer_images[@]} -gt 0 ]]; then
                    # Create composite by layering back to front
                    if [[ ${#layer_images[@]} -eq 1 ]]; then
                        # Only one layer, just use it
                        cp "${layer_images[0]}" "/tmp/composited.png"
                    else
                        # Multiple layers - composite them
                        # Start with transparent canvas sized to fit all layers
                        # We'll use the first layer as base size reference
                        magick "${layer_images[0]}" -format "%w %h" info:/tmp/base_size.txt 2>/dev/null
                        read base_w base_h < /tmp/base_size.txt 2>/dev/null
                        
                        if [[ -n "$base_w" && -n "$base_h" ]]; then
                            # Create transparent canvas
                            magick -size "${base_w}x${base_h}" xc:none "/tmp/composite_base.png"
                            
                            # Composite each layer in order
                            composite_cmd="magick /tmp/composite_base.png"
                            for layer_img in "${layer_images[@]}"; do
                                composite_cmd+=" $layer_img -composite"
                            done
                            composite_cmd+=" /tmp/composited.png"
                            
                            # Execute composite command and check for errors
                            if ! eval "$composite_cmd"; then
                                echo "ERROR: Composite command failed: $composite_cmd" >&2
                                # Fallback to single layer if composite fails
                                cp "${layer_images[0]}" "/tmp/composited.png"
                            fi
                        else
                            # Fallback if we can't get size
                            cp "${layer_images[0]}" "/tmp/composited.png"
                        fi
                    fi
                    
                    # Create thumbnail of composite in background
                    magick "/tmp/composited.png" -thumbnail x500 -strip -quality 85 "png:$out" &
                    thumbnail_pid=$!
                    echo "Using multi-layer composite from preset: ${#layer_images[@]} layers"
                    
                    # Wait for thumbnail command to complete
                    wait $thumbnail_pid
                    
                    # Clean up temporary files
                    rm -f /tmp/layer_opacity_*.png /tmp/composited.png /tmp/composite_base.png /tmp/base_size.txt 2>/dev/null
                else
                    # No valid layers found, fallback
                    preset_name="${filename%.preset}"
                    magick -size 500x500 xc:#4a90e2 -gravity center -fill white -pointsize 36 -annotate +0+0 "$preset_name" -strip -quality 85 "png:$out" &
                    echo "Fallback: No valid layers, creating preset thumbnail for $preset_name"
                fi
            else
                # No layers found, fallback
                preset_name="${filename%.preset}"
                magick -size 500x500 xc:#4a90e2 -gravity center -fill white -pointsize 36 -annotate +0+0 "$preset_name" -strip -quality 85 "png:$out" &
                echo "Fallback: No layers found, creating preset thumbnail for $preset_name"
            fi
        else
            # Fallback if TOML file doesn't exist
            preset_name="${filename%.preset}"
            magick -size 500x500 xc:#4a90e2 -gravity center -fill white -pointsize 36 -annotate +0+0 "$preset_name" -strip -quality 85 "png:$out" &
            echo "Fallback: TOML not found, creating preset thumbnail for $preset_name"
        fi
    else
        # Regular image file - create thumbnail
        magick "$file" -thumbnail x500 -strip -quality 85 "png:$out" &
    fi
    
    # Limit concurrent jobs if batch_size > 0
    if (( cache_batch_size > 0 )); then
        while (( $(jobs -rp | wc -l) >= cache_batch_size )); do
            wait -n
        done
    fi
done

wait

echo "Thumbnail generation complete."
