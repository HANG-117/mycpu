#include <rtthread.h>

#include "board.h"

static struct rt_semaphore smoke_sem;
static struct rt_mailbox smoke_mb;
static rt_ubase_t smoke_mb_pool[4];

RT_USED volatile rt_uint32_t rtthread_smoke_signature[8];

static void heap_smoke_check(void)
{
    rt_uint8_t *buf;
    rt_size_t i;

    buf = (rt_uint8_t *)rt_malloc(32);
    if (buf == RT_NULL)
    {
        rtthread_smoke_signature[6] = 0xBAD0EA01u;
        mycpu_led_write(0xBAD0EA01u);
        return;
    }

    for (i = 0; i < 32; i++)
        buf[i] = (rt_uint8_t)(0x40u + i);

    for (i = 0; i < 32; i++)
    {
        if (buf[i] != (rt_uint8_t)(0x40u + i))
        {
            rtthread_smoke_signature[6] = 0xBAD0EA02u;
            mycpu_led_write(0xBAD0EA02u);
            rt_free(buf);
            return;
        }
    }

    rt_free(buf);
    rtthread_smoke_signature[6] = 0x48454150u;
    mycpu_led_write(0x48454150u);
}

static void producer_entry(void *parameter)
{
    rt_uint32_t count = 0;

    (void)parameter;

    while (1)
    {
        count++;
        rtthread_smoke_signature[0] = 0xA5000000u | (count & 0x0000FFFFu);
        mycpu_led_write(0xA5000000u | (count & 0x0000FFFFu));

        rt_mb_send(&smoke_mb, (rt_ubase_t)count);
        rt_sem_release(&smoke_sem);
        rt_thread_mdelay(10);
    }
}

static void consumer_entry(void *parameter)
{
    rt_ubase_t msg;

    (void)parameter;

    while (1)
    {
        rt_sem_take(&smoke_sem, RT_WAITING_FOREVER);
        if (rt_mb_recv(&smoke_mb, &msg, 0) == RT_EOK)
        {
            rtthread_smoke_signature[1] = 0x5A000000u | ((rt_uint32_t)msg & 0x0000FFFFu);
            mycpu_seg_write((rt_uint32_t)msg);
        }

        rtthread_smoke_signature[2]++;
        rt_thread_mdelay(5);
    }
}

int main(void)
{
    rt_thread_t producer;
    rt_thread_t consumer;

    rtthread_smoke_signature[3] = 0x52544F53u;

    rt_sem_init(&smoke_sem, "sem", 0, RT_IPC_FLAG_FIFO);
    rt_mb_init(&smoke_mb, "mb", smoke_mb_pool,
               sizeof(smoke_mb_pool) / sizeof(smoke_mb_pool[0]),
               RT_IPC_FLAG_FIFO);

    heap_smoke_check();

    producer = rt_thread_create("prod", producer_entry, RT_NULL,
                                1024, 5, 5);
    consumer = rt_thread_create("cons", consumer_entry, RT_NULL,
                                1024, 6, 5);

    if (producer != RT_NULL)
        rt_thread_startup(producer);
    else
        rtthread_smoke_signature[4] = 1;

    if (consumer != RT_NULL)
        rt_thread_startup(consumer);
    else
        rtthread_smoke_signature[5] = 1;

    return 0;
}
