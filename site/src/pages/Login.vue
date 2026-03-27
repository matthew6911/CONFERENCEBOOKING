<template>
  <div class="auth-page">
    <div class="auth-card">
      <h1 class="auth-title-neon">CONFERENCE BOOKING</h1>
      <form @submit.prevent="submit">
        <div class="form-group">
          <label>Email</label>
          <input v-model="email" type="email" required />
        </div>
        <div class="form-group">
          <label>Пароль</label>
          <input v-model="password" type="password" required />
        </div>
        <div class="form-group">
          <label>Капча: {{ captchaQuestion }}</label>
          <input v-model="captchaAnswer" type="number" required />
        </div>
        <p class="error" v-if="error">{{ error }}</p>
        <button type="submit" class="btn" :disabled="loading">Войти</button>
      </form>
      <p class="auth-footer">Нет аккаунта? <router-link to="/register">Регистрация</router-link></p>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from "vue";
import { useRouter } from "vue-router";
import { apiJson, setTokens } from "../api";

const router = useRouter();
const email = ref("");
const password = ref("");
const error = ref("");
const loading = ref(false);
const captchaQuestion = ref("");
const captchaExpected = ref(0);
const captchaAnswer = ref("");

function generateCaptcha() {
  const a = Math.floor(Math.random() * 9) + 1;
  const b = Math.floor(Math.random() * 9) + 1;
  captchaExpected.value = a + b;
  captchaQuestion.value = `${a} + ${b} = ?`;
  captchaAnswer.value = "";
}

onMounted(() => {
  generateCaptcha();
});

async function submit() {
  error.value = "";
  if (Number(captchaAnswer.value) !== captchaExpected.value) {
    error.value = "Неверная капча. Попробуйте ещё раз.";
    generateCaptcha();
    return;
  }
  loading.value = true;
  try {
    const data = await apiJson("/auth/login", {
      method: "POST",
      body: JSON.stringify({ email: email.value, password: password.value }),
    });
    setTokens(data.accessToken, data.refreshToken, data.user);
    router.push("/");
  } catch (e) {
    error.value = e.data?.error || e.message || "Ошибка входа";
  } finally {
    loading.value = false;
  }
}
</script>
