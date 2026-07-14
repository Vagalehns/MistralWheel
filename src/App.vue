<template>
  <div class="app-container">
    <!-- Header -->
    <header class="header">
      <h1>🎡 Wheel of Fortune</h1>
    </header>

    <!-- Main Content -->
    <main class="main-content">
      <!-- Input Section -->
      <section class="input-section">
        <div class="input-group">
          <textarea
            v-model="rawInput"
            placeholder="Enter your options here, one per line..."
            class="input-textarea"
            @keydown.tab.prevent="addItems"
          ></textarea>
          <button
            @click="addItems"
            class="btn btn-primary"
            :disabled="!rawInput.trim()"
          >
            Add to Wheel
          </button>
        </div>
        <p class="hint">
          <span>💡 </span>
          Empty lines, emojis, and lines starting with _ will be automatically removed
        </p>
      </section>

      <!-- Wheel Section -->
      <section class="wheel-section">
        <div class="wheel-container" @click="spinWheel" :class="{ 'spinning': isSpinning }">
          <div
            class="wheel"
            :style="{
              transform: `rotate(${wheelRotation}deg)`,
              transition: isSpinning ? 'transform 4s cubic-bezier(0.17, 0.67, 0.12, 0.99)' : 'none'
            }"
          >
            <div
              v-for="(item, index) in wheelItems"
              :key="index"
              class="wheel-segment"
              :style="{
                transform: `rotate(${index * segmentAngle}deg)`,
                backgroundColor: getSegmentColor(index)
              }"
            >
              <span class="segment-text">{{ item }}</span>
            </div>
          </div>
          <div class="wheel-center" @click="spinWheel">
            <div class="center-arrow" :class="{ 'pulse': !isSpinning && wheelItems.length > 0 }"></div>
          </div>
          <div class="wheel-pointer"></div>
        </div>

        <!-- Selected Item Display -->
        <div v-if="selectedItem" class="selected-item">
          <div class="selected-badge">
            <span class="badge-icon">🎯</span>
            <span class="badge-text">{{ selectedItem }}</span>
          </div>
          <div class="selected-actions">
            <button @click="copySelected" class="btn btn-icon" title="Copy">
              <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <rect x="9" y="9" width="13" height="13" rx="2" ry="2"></rect>
                <path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"></path>
              </svg>
            </button>
            <button @click="removeSelected" class="btn btn-icon btn-danger" title="Remove">
              <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <circle cx="12" cy="12" r="10"></circle>
                <line x1="15" y1="9" x2="9" y2="15"></line>
                <line x1="9" y1="9" x2="15" y2="15"></line>
              </svg>
            </button>
            <button @click="spinAgain" class="btn btn-icon btn-success" title="Spin Again">
              <svg xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M23 4v6h-6"></path>
                <path d="M20.5 15a9 9 0 1 0-9 9 9 9 0 0 0 9-9z"></path>
              </svg>
            </button>
          </div>
        </div>

        <!-- Empty State -->
        <div v-else-if="wheelItems.length === 0" class="empty-state">
          <p>Add some items to spin the wheel!</p>
        </div>
      </section>

      <!-- Items List -->
      <section v-if="wheelItems.length > 0" class="items-section">
        <h3>Items on Wheel ({{ wheelItems.length }})</h3>
        <div class="items-grid">
          <div v-for="(item, index) in wheelItems" :key="index" class="item-card">
            <span class="item-text">{{ item }}</span>
            <button @click="removeItem(index)" class="btn btn-sm btn-danger" title="Remove">
              <svg xmlns="http://www.w3.org/2000/svg" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <line x1="18" y1="6" x2="6" y2="18"></line>
                <line x1="6" y1="6" x2="18" y2="18"></line>
              </svg>
            </button>
          </div>
        </div>
        <button @click="clearAll" class="btn btn-secondary btn-sm">Clear All Items</button>
      </section>
    </main>

    <!-- Toast Notification -->
    <div v-if="toastMessage" class="toast" :class="toastType">
      {{ toastMessage }}
    </div>
  </div>
</template>

<script>
// Emoji regex pattern
const emojiRegex = /[\x{1F300}-\x{1F6FF}\x{1F900}-\x{1F9FF}\x{1FA00}-\x{1FA6F}\x{1FA70}-\x{1FAFF}\x{2600}-\x{26FF}\x{2700}-\x{27BF}\x{23E9}-\x{23F3}\x{25AA}-\x{25AB}\x{24C2}-\x{1F251}\x{1F004}\x{1F0CF}\x{1F170}-\x{1F251}]/gu;

const colors = [
  '#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4',
  '#FFEAA7', '#DDA0DD', '#98D8C8', '#F7DC6F',
  '#BB8FCE', '#85C1E9', '#F8C471', '#82E0AA'
];

export default {
  name: 'App',
  data() {
    return {
      rawInput: '',
      wheelItems: [],
      isSpinning: false,
      selectedItem: null,
      selectedIndex: null,
      wheelRotation: 0,
      toastMessage: '',
      toastType: 'info'
    };
  },
  computed: {
    segmentAngle() {
      return 360 / this.wheelItems.length;
    }
  },
  methods: {
    // Filter and clean input text
    cleanText(text) {
      // Remove emojis
      let cleaned = text.replace(emojiRegex, '');
      // Trim whitespace
      cleaned = cleaned.trim();
      return cleaned;
    },
    
    // Check if line should be filtered out
    shouldFilterLine(line) {
      const cleaned = this.cleanText(line);
      // Filter out: empty lines, lines starting with _
      return cleaned === '' || line.trim().startsWith('_');
    },
    
    // Add items from textarea to wheel
    addItems() {
      if (!this.rawInput.trim()) return;

      const lines = this.rawInput.split('\n');
      const newItems = [];

      for (const line of lines) {
        if (!this.shouldFilterLine(line)) {
          const cleaned = this.cleanText(line);
          if (cleaned && !this.wheelItems.includes(cleaned)) {
            newItems.push(cleaned);
          }
        }
      }

      if (newItems.length > 0) {
        this.wheelItems = [...this.wheelItems, ...newItems];
        this.rawInput = '';
        this.showToast(`${newItems.length} item(s) added to wheel`, 'success');
      } else {
        this.showToast('No valid items to add', 'warning');
      }
    },
    
    // Get color for wheel segment
    getSegmentColor(index) {
      return colors[index % colors.length];
    },
    
    // Spin the wheel
    spinWheel() {
      if (this.isSpinning || this.wheelItems.length === 0) return;

      this.isSpinning = true;
      this.selectedItem = null;
      this.selectedIndex = null;

      // Calculate random rotation
      // We want to spin multiple full rotations plus a bit more
      const fullRotations = 5;
      const extraRotation = Math.random() * 360;
      const targetRotation = 360 * fullRotations + extraRotation;
      
      this.wheelRotation = targetRotation;

      // After animation completes, select the winning item
      setTimeout(() => {
        this.isSpinning = false;
        
        // Calculate which segment the pointer is pointing at
        // The pointer is at 0 degrees (top)
        // We need to account for the rotation and find the segment at the top
        const normalizedRotation = this.wheelRotation % 360;
        const segmentSize = 360 / this.wheelItems.length;
        
        // Find which segment is at the top (0 degrees)
        // The segment that starts at -normalizedRotation and ends at -normalizedRotation + segmentSize
        // wraps around
        let winningIndex = Math.floor((360 - normalizedRotation) / segmentSize);
        winningIndex = winningIndex % this.wheelItems.length;
        
        this.selectedIndex = winningIndex;
        this.selectedItem = this.wheelItems[winningIndex];
        
        // Reset rotation to the winning position for smooth transition
        const winningRotation = 360 - (winningIndex * segmentSize) - (segmentSize / 2);
        this.wheelRotation = winningRotation;
        
        this.showToast(`Selected: ${this.selectedItem}`, 'success');
      }, 4000);
    },
    
    // Spin again
    spinAgain() {
      this.selectedItem = null;
      this.selectedIndex = null;
      this.spinWheel();
    },
    
    // Copy selected item to clipboard
    async copySelected() {
      if (!this.selectedItem) return;
      
      try {
        await navigator.clipboard.writeText(this.selectedItem);
        this.showToast('Copied to clipboard!', 'success');
      } catch (err) {
        // Fallback for older browsers
        const textarea = document.createElement('textarea');
        textarea.value = this.selectedItem;
        document.body.appendChild(textarea);
        textarea.select();
        document.execCommand('copy');
        document.body.removeChild(textarea);
        this.showToast('Copied to clipboard!', 'success');
      }
    },
    
    // Remove selected item
    removeSelected() {
      if (this.selectedIndex !== null && this.selectedIndex < this.wheelItems.length) {
        const removed = this.wheelItems.splice(this.selectedIndex, 1)[0];
        this.selectedItem = null;
        this.selectedIndex = null;
        this.wheelRotation = 0;
        this.showToast(`Removed: ${removed}`, 'info');
      }
    },
    
    // Remove specific item by index
    removeItem(index) {
      const removed = this.wheelItems.splice(index, 1)[0];
      
      // If the removed item was the selected one, clear selection
      if (this.selectedIndex === index) {
        this.selectedItem = null;
        this.selectedIndex = null;
      } else if (this.selectedIndex !== null && this.selectedIndex > index) {
        // Adjust selected index if we removed an item before it
        this.selectedIndex--;
      }
      
      this.wheelRotation = 0;
      this.showToast(`Removed: ${removed}`, 'info');
    },
    
    // Clear all items
    clearAll() {
      this.wheelItems = [];
      this.selectedItem = null;
      this.selectedIndex = null;
      this.wheelRotation = 0;
      this.showToast('All items cleared', 'info');
    },
    
    // Show toast notification
    showToast(message, type = 'info') {
      this.toastMessage = message;
      this.toastType = type;
      
      setTimeout(() => {
        this.toastMessage = '';
        this.toastType = 'info';
      }, 3000);
    }
  },
  mounted() {
    // Load saved items from localStorage if available
    const savedItems = localStorage.getItem('wheelItems');
    if (savedItems) {
      this.wheelItems = JSON.parse(savedItems);
    }
    
    // Save items to localStorage when they change
    window.addEventListener('beforeunload', () => {
      localStorage.setItem('wheelItems', JSON.stringify(this.wheelItems));
    });
  },
  beforeUnmount() {
    localStorage.setItem('wheelItems', JSON.stringify(this.wheelItems));
  }
};
</script>

<style scoped>
.app-container {
  display: flex;
  flex-direction: column;
  min-height: 100vh;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
}

.header {
  text-align: center;
  padding: 20px;
  background: rgba(255, 255, 255, 0.1);
  backdrop-filter: blur(10px);
}

.header h1 {
  margin: 0;
  color: white;
  font-size: 2rem;
  font-weight: 700;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.3);
}

.main-content {
  flex: 1;
  padding: 20px;
  max-width: 900px;
  margin: 0 auto;
  width: 100%;
}

.input-section {
  margin-bottom: 30px;
  background: rgba(255, 255, 255, 0.95);
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
}

.input-group {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.input-textarea {
  flex: 1;
  padding: 14px;
  border: 2px solid #e0e0e0;
  border-radius: 12px;
  font-size: 16px;
  font-family: inherit;
  resize: vertical;
  min-height: 120px;
  transition: border-color 0.3s, box-shadow 0.3s;
}

.input-textarea:focus {
  outline: none;
  border-color: #667eea;
  box-shadow: 0 0 0 3px rgba(102, 126, 234, 0.2);
}

.input-textarea::placeholder {
  color: #999;
}

.hint {
  margin: 8px 0 0 0;
  color: #666;
  font-size: 14px;
  display: flex;
  align-items: center;
  gap: 6px;
}

.wheel-section {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 30px;
  background: rgba(255, 255, 255, 0.95);
  border-radius: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
  margin-bottom: 20px;
}

.wheel-container {
  position: relative;
  width: 400px;
  height: 400px;
  cursor: pointer;
  user-select: none;
}

.wheel {
  position: absolute;
  width: 100%;
  height: 100%;
  border-radius: 50%;
  border: 8px solid #333;
  box-shadow: 
    0 0 0 8px rgba(255, 255, 255, 0.3),
    0 0 30px rgba(0, 0, 0, 0.3),
    inset 0 0 30px rgba(0, 0, 0, 0.1);
  overflow: hidden;
  transform-origin: center;
}

.wheel.spinning {
  cursor: waiting;
}

.wheel-segment {
  position: absolute;
  width: 50%;
  height: 50%;
  left: 50%;
  top: 0;
  transform-origin: left center;
  display: flex;
  align-items: center;
  justify-content: flex-end;
  padding-right: 40px;
  box-sizing: border-box;
  transition: background-color 0.3s;
}

.wheel-segment:hover {
  filter: brightness(1.1);
}

.segment-text {
  font-size: 14px;
  font-weight: 600;
  color: white;
  text-shadow: 0 1px 3px rgba(0, 0, 0, 0.5);
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  max-width: 100%;
  transform: rotate(-90deg) translateY(-50%);
  transform-origin: center;
}

.wheel-center {
  position: absolute;
  width: 80px;
  height: 80px;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.3);
  z-index: 10;
  cursor: pointer;
  transition: transform 0.2s, box-shadow 0.2s;
}

.wheel-center:hover {
  transform: translate(-50%, -50%) scale(1.05);
  box-shadow: 0 6px 30px rgba(0, 0, 0, 0.4);
}

.center-arrow {
  width: 0;
  height: 0;
  border-left: 12px solid transparent;
  border-right: 12px solid transparent;
  border-top: 18px solid white;
  transform: rotate(90deg);
  transition: transform 0.5s;
}

.center-arrow.pulse {
  animation: pulse 2s infinite;
}

@keyframes pulse {
  0%, 100% { transform: rotate(90deg) scale(1); }
  50% { transform: rotate(90deg) scale(1.1); }
}

.wheel-pointer {
  position: absolute;
  width: 20px;
  height: 40px;
  top: -10px;
  left: 50%;
  transform: translateX(-50%);
  background: #333;
  clip-path: polygon(0 100%, 50% 0, 100% 100%);
  z-index: 20;
}

.selected-item {
  margin-top: 20px;
  text-align: center;
}

.selected-badge {
  display: inline-flex;
  align-items: center;
  gap: 10px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 12px 24px;
  border-radius: 24px;
  box-shadow: 0 4px 20px rgba(102, 126, 234, 0.4);
  animation: bounceIn 0.5s;
}

@keyframes bounceIn {
  0% { transform: scale(0.9); opacity: 0; }
  50% { transform: scale(1.05); }
  100% { transform: scale(1); opacity: 1; }
}

.badge-icon {
  font-size: 20px;
}

.badge-text {
  font-size: 18px;
  font-weight: 600;
}

.selected-actions {
  display: flex;
  justify-content: center;
  gap: 12px;
  margin-top: 16px;
}

.empty-state {
  text-align: center;
  color: #999;
  font-size: 16px;
  padding: 20px;
}

.items-section {
  background: rgba(255, 255, 255, 0.95);
  border-radius: 16px;
  padding: 20px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
}

.items-section h3 {
  margin: 0 0 16px 0;
  color: #333;
  font-size: 18px;
}

.items-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 12px;
  margin-bottom: 16px;
}

.item-card {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 16px;
  background: white;
  border: 2px solid #e0e0e0;
  border-radius: 12px;
  transition: all 0.3s;
}

.item-card:hover {
  border-color: #667eea;
  box-shadow: 0 2px 10px rgba(102, 126, 234, 0.2);
}

.item-text {
  font-size: 14px;
  color: #333;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  flex: 1;
}

.toast {
  position: fixed;
  bottom: 30px;
  left: 50%;
  transform: translateX(-50%) translateY(100px);
  background: white;
  color: #333;
  padding: 14px 28px;
  border-radius: 12px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.2);
  font-size: 16px;
  font-weight: 500;
  z-index: 1000;
  opacity: 0;
  transition: all 0.3s;
}

.toast.show {
  transform: translateX(-50%) translateY(0);
  opacity: 1;
}

.toast.success {
  background: #4CAF50;
  color: white;
}

.toast.warning {
  background: #FF9800;
  color: white;
}

.toast.info {
  background: #2196F3;
  color: white;
}

/* Button Styles */
.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  padding: 12px 24px;
  border: none;
  border-radius: 12px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: all 0.3s;
}

.btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
}

.btn-primary {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
}

.btn-primary:hover:not(:disabled) {
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(102, 126, 234, 0.4);
}

.btn-secondary {
  background: #f0f0f0;
  color: #333;
}

.btn-secondary:hover {
  background: #e0e0e0;
}

.btn-danger {
  background: #ff4757;
  color: white;
}

.btn-danger:hover {
  background: #ff3838;
}

.btn-success {
  background: #4CAF50;
  color: white;
}

.btn-success:hover {
  background: #45a049;
}

.btn-icon {
  width: 44px;
  height: 44px;
  padding: 0;
  border-radius: 12px;
}

.btn-sm {
  padding: 6px 12px;
  font-size: 14px;
}

@media (max-width: 768px) {
  .wheel-container {
    width: 300px;
    height: 300px;
  }
  
  .segment-text {
    font-size: 12px;
    padding-right: 20px;
  }
  
  .items-grid {
    grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
  }
}
</style>
